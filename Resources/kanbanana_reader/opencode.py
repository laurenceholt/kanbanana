"""OpenCode 2 local history. Treat each top-level session as one conversation."""
from contextlib import closing
import json
import re
import sqlite3
import time

from . import adapters
from .parsers import delivered_state, question_text, request, stamp


def database():
    return adapters.readonly(adapters.HOME / ".local/share/opencode/opencode.db")


def requests_for(con, sid, limit, before=None):
    sql = """SELECT id, time_created, json_extract(data, '$.text') AS text
             FROM session_message WHERE session_id=? AND type='user'"""
    params = [sid]
    if before:
        anchor = con.execute("SELECT seq FROM session_message WHERE session_id=? AND type='user' AND id=?",
                             (sid, before)).fetchone()
        if not anchor:
            raise ValueError("History changed; reload the latest page")
        sql += " AND seq < ?"
        params.append(anchor["seq"])
    rows = con.execute(sql + " ORDER BY seq DESC LIMIT ?", (*params, limit))
    requests = []
    for row in rows:
        text = row["text"]
        if not isinstance(text, str):
            raise adapters.UnsupportedFormat()
        requests.append(request(row["id"], text.strip() or "Attachment", stamp(row["time_created"])))
    return requests[::-1]


def history(sid, before):
    with closing(database()) as con:
        con.execute("BEGIN")
        if not con.execute("SELECT 1 FROM session_v2 WHERE id=? AND parent_id IS NULL", (sid,)).fetchone():
            raise ValueError("History unavailable")
        return requests_for(con, sid, 51, before)


def last_message(con, sid, kind):
    return con.execute("""SELECT id, seq, time_created, time_updated FROM session_message
                          WHERE session_id=? AND type=? ORDER BY seq DESC LIMIT 1""", (sid, kind)).fetchone()


def last_reply(con, mid, active):
    # Assistant content is normalized into separate rows. Never use reasoning,
    # generic tool inputs, command output or raw error payloads for summaries.
    text = []
    question = None
    activity = 0
    for part in con.execute("""SELECT type, time_updated,
            CASE WHEN type='text' THEN json_extract(data,'$.text')
                 WHEN json_extract(data,'$.name')='question'
                    AND json_extract(data,'$.state.status') IN ('pending','running')
                 THEN json_extract(data,'$.state.input.questions') END AS value
            FROM session_part WHERE message_id=? AND type IN ('text','tool') ORDER BY ordinal""", (mid,)):
        activity = max(activity, stamp(part["time_updated"]))
        if part["type"] == "text" and isinstance(part["value"], str):
            text.append(part["value"])
        elif active and part["type"] == "tool" and part["value"]:
            questions = json.loads(part["value"])
            if isinstance(questions, list):
                question = question_text({"questions": questions})
    return "\n".join(text).strip(), question, activity


def observation(con, session, children, jobs):
    sid = session["id"]
    asks = requests_for(con, sid, 1)
    user = last_message(con, sid, "user")
    answer = last_message(con, sid, "assistant")
    idle = last_message(con, sid, "idle")
    busy_at, idle_at = stamp(session["time_busy"]), stamp(session["time_idle"])
    last = max((m for m in (user, answer, idle) if m), key=lambda m: m["seq"], default=None)
    event = last["id"] if last else sid
    when = max(busy_at, idle_at, stamp(last["time_updated"]) if last else 0)
    active = busy_at > idle_at or (last is not None and last is not idle and
                                   (not idle_at or stamp(last["time_created"]) > idle_at))
    report, question = "", None
    if answer and (not user or answer["seq"] > user["seq"]) and (not active or stamp(answer["time_created"]) >= busy_at):
        report, question, activity = last_reply(con, answer["id"], active)
        when = max(when, activity)
    if session["time_suspended"] and stamp(session["time_suspended"]) >= max(busy_at, idle_at):
        return asks, "needsMe", "Session suspended", "", stamp(session["time_suspended"]), event + ":suspended"
    if active:
        if question:
            return asks, "needsMe", "Question", question, when, event + ":question"
        return asks, "running", "Working", "", when, event + ":busy"
    outcome = session["idle_outcome"]
    if idle_at and outcome in ("failed", "cancelled", "canceled", "interrupted", "aborted"):
        reason = "OpenCode reported an error" if outcome == "failed" else "Interrupted"
        return asks, "needsMe", reason, "", when, event + ":" + outcome
    # An idle parent may have delegated work. Only a child with a current busy
    # signal or a newer live job can override completion. Old shell job rows can
    # remain marked running indefinitely, including after a successful reply.
    pending = children.get(sid, 0)
    if pending and time.time() - pending <= 120:
        return asks, "running", "Subagent working", "", max(when, pending), event + ":child"
    job = jobs.get(sid, 0)
    if job > when and time.time() - job <= 120:
        return asks, "running", "Background job running", "", job, event + ":job"
    if idle_at and outcome == "succeeded":
        state, reason = delivered_state(report)
        return asks, state, reason, report, when, event + ":done"
    return asks, "unknown", "No confirmed OpenCode outcome", "", when, event


def cards(cutoff, tracked_ids=()):
    found = adapters.SourceBatch()
    with closing(database()) as con:
        con.execute("BEGIN")
        adapters.require_columns(con, "session_v2", ["id", "directory", "title", "parent_id", "time_archived",
            "time_updated", "time_busy", "time_idle", "time_suspended", "idle_outcome"])
        adapters.require_columns(con, "session_message", ["id", "session_id", "seq", "type", "data", "time_created", "time_updated"])
        adapters.require_columns(con, "session_part", ["message_id", "ordinal", "type", "data", "time_updated"])
        jobs = {}
        if con.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='job'").fetchone():
            for job in con.execute("""SELECT session_id, MAX(time_updated) AS activity FROM job
                                      WHERE status='running' GROUP BY session_id"""):
                jobs[job["session_id"]] = stamp(job["activity"])
        children = {}
        for child in con.execute("""SELECT parent_id, MAX(time_busy, time_updated) AS activity FROM session_v2
                WHERE parent_id IS NOT NULL AND time_archived IS NULL AND time_suspended IS NULL
                AND time_busy > COALESCE(time_idle, 0)"""):
            parent = child["parent_id"]
            children[parent] = max(children.get(parent, 0), stamp(child["activity"]))
        for row in con.execute("""SELECT id, directory, title, time_updated, time_busy, time_idle,
                idle_outcome, time_suspended, time_archived FROM session_v2 WHERE parent_id IS NULL"""):
            sid = row["id"]
            if not isinstance(sid, str) or not re.fullmatch(r"ses_[A-Za-z0-9_-]{1,128}", sid):
                found.failed(adapters.UnsupportedFormat())
                continue
            tracked = "opencode:" + sid in tracked_ids
            updated = max(stamp(row[field]) for field in ("time_updated", "time_busy", "time_idle", "time_suspended"))
            if not tracked and (row["time_archived"] is not None or max(updated, children.get(sid, 0), jobs.get(sid, 0)) < cutoff):
                continue
            try:
                if not isinstance(row["title"] or "", str) or not isinstance(row["directory"], str):
                    raise adapters.UnsupportedFormat()
                parsed = observation(con, row, children, jobs)
                if not tracked and not parsed[0] and not row["time_busy"] and not row["time_idle"]:
                    continue  # Empty tabs have no work yet.
                found.append(adapters.base_card("opencode", sid, row["title"] or "OpenCode conversation",
                    row["directory"], updated, parsed, "opencode://session/" + sid))
            except (ValueError, TypeError, adapters.UnsupportedFormat) as error:
                found.failed(error)
            except sqlite3.OperationalError as error:
                if "malformed json" not in str(error).lower():
                    raise
                found.failed(adapters.UnsupportedFormat())
    return found
