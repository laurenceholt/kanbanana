"""Synthetic OpenCode 2.6 fixtures. No native sessions or API access."""
import json
from pathlib import Path
import sqlite3
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parents[1] / "Resources"))
from kanbanana_reader import adapters, worker


class OpenCodeTests(unittest.TestCase):
    def setUp(self):
        root = tempfile.TemporaryDirectory()
        self.addCleanup(root.cleanup)
        home = Path(root.name)
        self.now = 1_800_000_000_000
        for setting in (patch.object(adapters, "HOME", home),
                        patch("time.time", return_value=self.now / 1000)):
            setting.start()
            self.addCleanup(setting.stop)
        self.path = home / ".local/share/opencode/opencode.db"
        self.path.parent.mkdir(parents=True)
        self.db = sqlite3.connect(self.path)
        self.addCleanup(self.db.close)
        self.db.executescript("""
            CREATE TABLE session_v2(id PRIMARY KEY, parent_id, title, directory, time_busy, time_idle,
                time_updated, idle_outcome, time_archived, time_suspended);
            CREATE TABLE session_message(id PRIMARY KEY, session_id, seq, type, time_created, time_updated, data);
            CREATE TABLE session_part(message_id, ordinal, type, data, time_updated);
            CREATE TABLE job(session_id, status, time_updated);
        """)
        self.db.execute("INSERT INTO session_v2 VALUES('ses_A',NULL,'Example','/demo',?,?,?,'succeeded',NULL,NULL)",
                        (self.now - 5000, self.now - 1000, self.now))
        self.message(1, "user", -5000, {"text": "Update labels"})
        self.message(2, "assistant", -2000, {"finish": "stop"})
        self.part(2, 0, "reasoning", {"text": "private reasoning"})
        self.part(2, 1, "text", {"text": "Labels updated."})
        self.message(3, "idle", -1000, {"outcome": "succeeded"})

    def message(self, seq, kind, offset, data):
        self.db.execute("INSERT INTO session_message VALUES(?, 'ses_A', ?, ?, ?, ?, ?)",
                        ("msg_" + str(seq), seq, kind, self.now + offset, self.now + offset, json.dumps(data)))

    def part(self, seq, ordinal, kind, data):
        self.db.execute("INSERT INTO session_part VALUES(?, ?, ?, ?, ?)",
                        ("msg_" + str(seq), ordinal, kind, json.dumps(data), self.now - 1500))

    def scan(self, tracked=()):
        self.db.commit()
        return adapters.scan_provider("opencode", tracked_ids=tracked)

    def card(self):
        result = self.scan()
        self.assertEqual(result["health"], {"status": "connected"})
        self.assertTrue(result["inventoryComplete"])
        self.assertEqual(result["knownIDs"], ["opencode:ses_A"])
        return result["cards"][0]

    def test_ready_readonly_filters_internal_text_and_stale_shell(self):
        self.db.execute("INSERT INTO job VALUES('ses_A','running',?)", (self.now - 7*86400000,))
        self.db.commit()
        before = self.path.read_bytes()
        card = self.card()
        self.assertEqual(card["state"], "ready")
        self.assertEqual(card["response"], "Labels updated.")
        self.assertEqual(card["requests"][0]["text"], "Update labels")
        self.assertEqual(card["folder"], "/demo")
        self.assertEqual(card["url"], "opencode://session/ses_A")
        self.assertNotIn("private", json.dumps(card))
        self.assertEqual(before, self.path.read_bytes())

    def test_new_work_clears_old_report_and_expires_without_fresh_evidence(self):
        encoder = worker.DeltaEncoder("opencode")
        self.assertEqual(len(list(encoder.frames(self.scan()))), 2)
        self.assertEqual(len(list(encoder.frames(self.scan()))), 1)
        self.message(4, "user", 0, {"text": "Run tests"})
        self.db.execute("UPDATE session_v2 SET time_busy=?", (self.now,))
        card = next(encoder.frames(self.scan()))["cards"][0]
        self.assertEqual((card["state"], card["response"]), ("running", ""))
        with patch("time.time", return_value=self.now/1000 + 121):
            self.assertEqual(self.card()["state"], "unknown")

    def test_live_question_and_resolution(self):
        self.db.execute("UPDATE session_v2 SET time_busy=?, time_idle=NULL, idle_outcome=NULL", (self.now - 5000,))
        self.db.execute("DELETE FROM session_message WHERE type='idle'")
        self.part(2, 2, "tool", {"name": "question", "state": {"status": "running",
            "input": {"questions": [{"question": "Which label?", "options": [{"label": "Blue"}]}],
                      "context": "private"}, "content": "private"}})
        card = self.card()
        self.assertEqual(card["state"], "needsMe")
        self.assertEqual(card["response"], "Which label?\n- Blue")
        self.db.execute("UPDATE session_part SET data=json_set(data,'$.state.status','completed') WHERE type='tool'")
        self.assertEqual(self.card()["state"], "running")
        self.db.execute("UPDATE session_v2 SET time_idle=?, idle_outcome='succeeded'", (self.now,))
        self.assertEqual(self.card()["state"], "ready")

    def test_failed_and_interrupted_runs_never_repeat_a_previous_delivery(self):
        for outcome in ("failed", "cancelled", "interrupted"):
            self.db.execute("UPDATE session_v2 SET idle_outcome=?", (outcome,))
            card = self.card()
            self.assertEqual((card["state"], card["response"]), ("needsMe", ""))
        self.db.execute("UPDATE session_v2 SET idle_outcome='unexpected'")
        self.assertEqual(self.card()["state"], "unknown")

    def test_child_jobs_and_fresh_background_activity_belong_to_parent(self):
        self.db.execute("INSERT INTO session_v2 VALUES('ses_B','ses_A','Child','/demo',?,NULL,?,NULL,NULL,NULL)",
                        (self.now, self.now))
        self.assertEqual(self.card()["state"], "running")
        self.db.execute("UPDATE session_v2 SET time_idle=? WHERE id='ses_B'", (self.now + 1,))
        self.assertEqual(self.card()["state"], "ready")
        self.db.execute("INSERT INTO job VALUES('ses_A','running',?)", (self.now,))
        self.assertEqual(self.card()["state"], "running")
        with patch("time.time", return_value=self.now/1000 + 121):
            self.assertEqual(self.card()["state"], "ready")

    def test_history_pages_only_user_messages(self):
        self.message(4, "system", 0, {"text": "private"})
        self.message(5, "synthetic", 0, {"text": "private"})
        for i in range(6, 58):
            self.message(i, "user", 0, {"text": "Ask " + str(i)})
        self.db.commit()
        page = worker.history_page("opencode", "opencode:ses_A", None)
        self.assertEqual(len(page["requests"]), 50)
        self.assertTrue(page["hasMore"])
        older = worker.history_page("opencode", "opencode:ses_A", page["requests"][0]["id"])
        self.assertFalse(older["hasMore"])
        self.assertEqual([r["text"] for r in older["requests"]], ["Update labels", "Ask 6", "Ask 7"])
        with self.assertRaises(ValueError):
            worker.history_page("opencode", "opencode:ses_A", "missing")

    def test_old_and_archived_sessions_are_only_kept_when_tracked(self):
        self.db.execute("UPDATE session_v2 SET time_busy=1,time_idle=2,time_updated=3")
        self.assertEqual(self.scan()["cards"], [])
        self.assertEqual(len(self.scan({"opencode:ses_A"})["cards"]), 1)
        self.db.execute("UPDATE session_v2 SET time_updated=?,time_archived=?", (self.now, self.now))
        self.assertEqual(self.scan()["cards"], [])
        self.assertEqual(len(self.scan({"opencode:ses_A"})["cards"]), 1)

    def test_partial_inventory_never_establishes_absence(self):
        self.db.execute("INSERT INTO session_v2 VALUES('invalid/id',NULL,'Private','/demo',?,NULL,?,NULL,NULL,NULL)",
                        (self.now, self.now))
        result = self.scan()
        self.assertFalse(result["inventoryComplete"])
        self.assertEqual(result["knownIDs"], ["opencode:ses_A"])
        self.assertEqual(result["health"]["status"], "partial")
        self.db.execute("DROP TABLE session_part")
        self.assertEqual(self.scan()["health"]["status"], "unsupported")

    def test_disabled_provider_never_opens_the_database(self):
        with patch.object(adapters, "DISABLED_PROVIDERS", {"opencode"}), patch.object(adapters, "readonly") as read:
            self.assertEqual(self.scan()["health"]["status"], "disabled")
            with self.assertRaises(ValueError):
                worker.history_page("opencode", "opencode:ses_A", None)
            read.assert_not_called()
