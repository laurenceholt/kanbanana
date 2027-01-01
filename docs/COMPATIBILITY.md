# Compatibility and limitations

Compatibility is based on dated observations and tests, not an official integration contract. The native-use matrix below records the September source-beta checks; later automated checks are listed separately.

## 0.4.15 beta 1

Build 20 unifies To do and reminders. Local tests cover migration of an existing board and restore from backup, blank notes, multiple reminders, missing histories, manual parking and preserving status when a reminder is completed. The tester reported a successful MacBook Air checklist on build 19. The tester also confirmed the upgrade and reminder check on the Air for build 20. All 127 Swift and 73 Python tests passed locally. [Both macOS 15 and 26 checks passed](https://github.com/laurenceholt/kanbanana/actions/runs/53077520058).

## 0.4.14 beta 1

Build 19 addresses the blank macOS Settings window observed during the build 18 installation test. Startup tests cover an immediate first batch of cards, a final inventory, disabled sources and a retry. Local runs passed 127 Swift tests and 73 Python tests. The [MacBook Air test](DOWNLOAD-TEST.md) includes opening Settings from both entry points and checking the scan result.

## 0.4.13 beta 1 — 31 December 2026

Build 18 packages the Studio changes for MacBook Air testing. Local checks passed for all 125 Swift tests with warnings treated as errors and 73 Python tests using the bundled runtime. These cover OpenCode monitoring and navigation, optional provider settings, card reminder persistence and collapsed layouts. An isolated empty home produced zero cards for all four integrations. Apple accepted the app and the APFS disk image. The ZIP, mounted app and a fresh copy from the image passed strict code signature, stapling and Gatekeeper checks with identical app contents. The earlier HFS+ image introduced Finder metadata on embedded files and was discarded. Separate Mac installation and live navigation checks remain pending.

SHA-256 for the candidate artifacts

```text
91be594e38562b8de9cb00a9b06a46eb3c7568a9edbaf75085f822ce35c15f08  kanbanana-0.4.13-arm64.zip
904ad9066982673bda6b9304c79e2a4062c748d24543df98952ac3f3808cecde  kanbanana-0.4.13-arm64.dmg
```

## OpenCode 2

Local build `0.4.13` adds opt-in monitoring of the OpenCode 2.6.3 SQLite layout. The reader joins top-level sessions to their latest user message, visible reply parts and execution timestamps. Request history uses indexed pages. Active child sessions contribute to their parent. A missing or changed schema cannot establish that an earlier session was deleted. Permission prompts without an observable local signal can be missed. Desktop navigation uses [OpenCode’s session URL](https://github.com/anomalyco/opencode/pull/64180). The database schema is an implementation detail and can change across releases.

## Reader exit recovery — 30 November 2026

Version `0.4.10`, build `14`, removes an unbounded Foundation `waitUntilExit()` dependency. A live 0.4.8 instance had no reader children but retained three waits for their exits; reconnect could not finish. An independent read-only scan found the missing updates, and restarting the installed app imported them. The replacement uses a termination callback plus a process-liveness fallback, with one-time completion and bounded TERM-to-KILL escalation. No source records or curation are rewritten by recovery.

All 119 Swift tests pass locally with warnings as errors, including natural exit and forced termination with the normal notification deliberately disabled. CI, notarization, installed-app verification and MacBook Air acceptance are tracked in the 0.4.10 draft release; Air acceptance remains required before publication.

## 0.4.9 release candidate — 25 November 2026

App version `0.4.9`, build `13`, collects the daily-use stability fixes. Local validation passed **118 Swift tests** with warnings as errors and **61 Python tests** under the bundled runtime. The read-only reader passed an isolated empty-source smoke check. The full Git history and the candidate diff passed secret scanning. Fictional Focus/Projects screenshots were regenerated and visually checked; the existing demo remains a 56-second portrait H.264/AAC video and its transcript makes no public-download or ChatGPT-support claim.

ChatGPT is explicitly opt-in on fresh installs and upgrades without recorded consent; tests cover consent persistence and preservation of the other privacy settings. Packaging now uses Swift’s reported executable directory. The isolated documentation renderer pins the supported native build layout because the newer default build engine no longer writes the description file it uses.

Current CI targets macOS 15 and 26 after GitHub retired macOS 14 runners on 2 November 2026. macOS 14 remains the deployment minimum, but its latest automated evidence is the September run below. The native titlebar regression test measures the actual titlebar height rather than assuming an OS-specific offset.

Developer ID signing, notarization, stapling and Gatekeeper checks passed on November 25 after the App Store Connect agreement was accepted. Both macOS 15 and 26 CI jobs passed ([run](https://github.com/laurenceholt/kanbanana/actions/runs/45725939204)). The 0.4.9 draft is superseded by 0.4.10 before MacBook Air acceptance; do not publish it.

## Limited ChatGPT catalog integration — 9 November 2026

The reader supports the `local_thread_catalog` table in `~/.codex/sqlite/codex.db`, filtered to `source_kind = 'chatgpt'`, with optional `active_chat_turns` freshness evidence. This is a desktop implementation detail, not a supported ChatGPT API. The catalog does not contain message bodies. Status values were checked against the installed desktop app’s async-status enum: 3 streaming, 4 unread, 5 realtime, 6 realtime busy. Unrecognized/null status stays unknown. Cached activity expires after 120 seconds unless a matching account/thread heartbeat was recorded within 30 seconds. Heartbeats do not change card revisions. Catalog inventories are never authoritative for deletion.

ChatGPT is a separate supervised provider and can be disabled independently. Cards open a validated canonical chatgpt.com URL. No cookies, tokens, private HTTP endpoints, or agent-only tools are used. Summaries and Needs me classification are unavailable for this integration. Synthetic Python coverage includes unknown/unread/running states, stale signals, account matching, retention, schema failures and incremental frames. Live read-only checks confirmed discovery of the two reported conversations; both currently have null completion status. Version `0.4.8`, build `12`, passes 61 Python tests and 115 Swift tests (the 114-test full suite plus the added catalog-status explanation test and affected empty-board tests), with Swift warnings treated as errors. Developer ID signing is used for the local app; this version is not yet notarized or published as a download. The installed 0.4.8 executable and readers were verified under `~/Applications/kanbanana.app`. Its live cache imported 33 ChatGPT cards, including both reported missing conversations, which remained unparked with unknown status. Existing project records, assignments, To do notes and priorities matched the private pre-upgrade backup.

## Continued Codex histories — 29 October 2026

Version `0.4.7`, build `11`, follows a continued paginated rollout whose filename carries a segment UUID and whose `session_meta.history_base` identifies the original conversation and inherited ordinal boundary. The reader retains the public card ID and navigation link, includes inherited requests only before that boundary, and reads current status/report from the active segment. Missing projections and unrecognized continuation metadata produce an unavailable observation instead of silently presenting the abandoned segment as current. All 54 Python tests pass, including synthetic continuation discovery, running/question/completion transitions, inherited history boundaries and malformed metadata. The Developer ID signed local build was installed and signature-verified. The affected live card advanced from an October 7 interruption to its current running turn; project records, assignments, priorities and to-do notes were preserved. This build is not yet notarized or published as a download.

## Codex capacity failures — 28 October 2026

Version `0.4.6`, build `10`, reads optional `error_json` from failed paginated Codex turns. Capacity failures remain Needs me and now include the provider’s explanation with a Model at capacity label. Missing/malformed errors retain the generic failure state; subsequent turns supersede the warning. All 52 Python reader tests pass, including failure → retry → completion and optional-schema handling. An isolated in-memory replay of the observed failed turn verified the capacity message without altering the source database. The Developer ID signed local build was installed and signature-verified; fresh observations resumed and project records, assignments, priorities and to-do notes were preserved. This build has not yet been notarized or published as a download.

## Standard application activation and mirroring investigation — 27 October 2026

Version `0.4.5`, build `9`, restores the visible native title, removes the custom content drag handle and uses regular application activation with a Dock icon and Command-Tab presence. The menu-bar controls remain. All 110 Swift tests pass with warnings treated as errors, including native key/main eligibility and window controls. Apple accepted and stapled both ZIP and DMG. On October 27, this candidate replaced the installed app after a private backup, and the temporary demo was closed. The existing board and project records were retained. Physical testing subsequently established that side/bottom resizing and full-board dragging worked, while Focus titlebar dragging failed. The maintainer then disabled JetKVM screen mirroring (the purple indicator) and confirmed that the Focus window became draggable again. This identifies mirroring interference in this setup; the exact interception mechanism has not been established. No further window workaround was needed. A synthetic test with the real SwiftUI board at both window sizes also confirmed that board content does not cover the native titlebar. Temporary event tracing was disabled and removed from source after the investigation.

## Direct window move handle — 26 October 2026

Version `0.4.4`, build `8`, adds a direct drag handle over the banana and app title in Focus and full-board layouts. It moves the window from content-view mouse events, bypassing the native titlebar drag initiation that remained unreliable in 0.4.3. Repeated drags of the installed Focus window changed its saved position by the expected amount and returned it to its original position. The underlying native titlebar failure is not yet explained; this verifies the alternative move handle, not a fix to macOS titlebar tracking.

All 110 Swift tests pass, including successive window movement and stopping on mouse release. The macOS 14/15 CI matrix passed ([run](https://github.com/laurenceholt/kanbanana/actions/runs/40341968246)). Apple accepted the ZIP and DMG; signature, stapling, Gatekeeper and checksum checks passed. The installed app uses the existing application data directory, with private backups retained before the upgrade. The maintainer subsequently reported that physical dragging and resizing still failed and that the window controls remained gray after clicking. The custom handle did not resolve the reported problem.

## Native window frame — 26 October 2026

Version `0.4.3`, build `7`, reserves a standard AppKit titlebar outside the SwiftUI board and removes the former simulated titlebar spacing. All 109 Swift tests pass, including native frame/content separation and repeated content resizing. The macOS 14/15 CI matrix passed ([run](https://github.com/laurenceholt/kanbanana/actions/runs/40329907452)). Apple accepted the ZIP and DMG; signature, stapling, Gatekeeper and checksum checks passed. The installed app's width and height were resized through native edges; titlebar drag tool calls completed, but a repeated controlled drag did not change the saved position, so movement is not yet verified. The board was left fully onscreen, and existing projects and acknowledgments survived the update. Sustained user confirmation after app switching remains outstanding.

## Window interaction update — 25 October 2026

Version `0.4.2`, build `6`, routes covered-window activation protection through a content-only view; every native mouse event still reaches AppKit. Tests cover titlebar/resize-edge exclusion and the shield returning to transparent hit testing after mouse-up. All 108 Swift tests pass with warnings treated as errors. Apple accepted both ZIP and DMG submissions; stapling and Gatekeeper checks passed. The installed Focus layout was visually checked, and all existing project records and acknowledgments survived relaunch. On October 26, the maintainer reported that the window still could not move, including after a clean restart. This change did not resolve the reported symptom.

During investigation, an old `0.3.0-beta.1` backup app was found running alongside the installed app against the same data directory. It was stopped after a private backup. This is a possible contributor to the earlier save conflicts and acknowledgment resets; the evidence does not establish an independent lifecycle defect.

## Onboarding update — 25 October 2026

Version `0.4.1`, build `5`, adds local-discovery onboarding, distinct empty states, Help links and guided summary setup. All 106 Swift tests (74 XCTest + 32 Swift Testing) pass with warnings treated as errors, along with all 50 Python tests. Synthetic renders were checked at Focus width and in the welcome/settings layouts. The guide uses synthetic data; no live API requests were made for this change. Apple accepted the 0.4.1 app ZIP and DMG on October 25; stapling, strict signature verification, checksums and Gatekeeper checks passed. The same source passed the macOS 14/15 CI matrix ([run](https://github.com/laurenceholt/kanbanana/actions/runs/40253300373)). The installed Mac Studio copy launches and its Focus Help menu was verified. A separate restart issue resurfaced nine previously acknowledged cards despite unchanged final conversation events; the nine marks were restored through the UI and verified against the pre-upgrade export. That export remains private for investigating the underlying issue.

## Release candidate checks — 19 October 2026

For app version `0.4.0` (build `4`, Apple Silicon), all 103 Swift tests passed with warnings treated as errors, all 50 Python tests passed, and the full Git history secret scan found no leaks. The Developer ID signed staging bundle passes deep/strict signature verification; its bundled Python reader passes an isolated empty-source smoke check without changing the signature. The same source commit passed the full macOS 14 and 15 CI matrix, including app packaging, secret audit and bundled-reader smoke checks ([run](https://github.com/laurenceholt/kanbanana/actions/runs/39271962103)). Apple accepted both the app ZIP and DMG on October 19; stapling and Gatekeeper checks passed. On October 25, the maintainer reported that this download installed and ran on a MacBook Air. Its board was empty, with the work believed to reside on a separate Mac Studio. This confirms a second-Mac installation, not provider discovery or the complete workflow; exact OS/provider versions were not supplied.

## Earlier automated checks — 18 October 2026

All 103 Swift tests (71 XCTest and 32 Swift Testing) passed with warnings treated as errors; all 50 Python tests passed. The bundled-runtime release build and isolated Focus/Projects screenshot rendering also passed. The fictional demo video was encoded, fully decoded without errors and inspected at sampled scenes. These checks do not establish Developer ID signing, notarization or compatibility on a second physical Mac.

## Native-use and CI evidence — September 2026

| Component | Evidence / support |
| --- | --- |
| Apple Silicon, macOS 26.1 | Local development and native UI use. On 16 September 2026, the refactored app was installed and launched over an existing v1 board: v2 migration preserved project records, assignments, priorities, to-do notes and summary settings; both readers connected and summaries resumed with the existing Keychain credential. Focus branding was checked in the running app. All 88 Swift tests, synthetic UI rendering and bundled-runtime build passed locally; 42 Python tests passed for the source beta. |
| macOS 14 / 15 | Apple Silicon CI: all 86 Swift tests and 42 Python tests, strict concurrency, app packaging, secret audit and bundled-reader smoke check passed on 16 September 2026 ([run](https://github.com/laurenceholt/kanbanana/actions/runs/35054817955)). This does not verify native provider transitions or GUI interactions on those OS versions. |
| Intel Mac | Not packaged or tested in this beta. |
| Claude Desktop Code 2.110.0 | Local session discovery and request history; previously verified exact local-session navigation. |
| Codex desktop bundle `com.openai.codex`, version 26.901.31953 | Local discovery, legacy and paginated histories. The installed app may be named ChatGPT; integration uses its bundle identity. |
| Claude Chat / Cowork | Not supported. |
| Remote, SSH, cloud-only sessions | No completeness guarantee. Only locally accessible records can appear. |

## Integration contract

Claude reads Desktop metadata under `~/Library/Application Support/Claude/claude-code-sessions` and transcript JSONL under `~/.claude/projects`. Codex reads `~/.codex/state_5.sqlite`, `thread_history_1.sqlite` where applicable, the session title index and referenced rollout histories. Settings accepts a custom Codex/Claude home. Desktop metadata remains at its normal path.

Native schemas and deep links are private implementation details and can change. Known Codex tables and columns are checked before querying. Unsupported formats and denied access are reported explicitly. Neither app's data or configuration is edited.

### Command-line sessions

Claude discovery starts from Desktop Code metadata and then reads its linked CLI transcript. A standalone Claude Code terminal session without that metadata is not discovered. Codex discovery explicitly includes `source = 'cli'` records in the supported local database, alongside `vscode` and `appServer`; synthetic reader tests cover inclusion. Navigation always uses a Codex Desktop deep link, not a terminal resume command. Terminal-only discovery, status transitions and resumption have not been validated end to end and are outside the promised desktop launch workflow.

### Codex tasks outside projects (17 October 2026)

Local top-level chats are discovered whether or not they have a saved Codex project. This includes user-started chats, agent-created top-level chats and scheduled runs; internal subagents and guardian reviews are excluded. Kanbanana initially groups a chat by its working folder, so its project label can differ from Codex's sidebar placement.

Some newer tasks use cloud-backed (durable) conversation history while executing against files on a connected Mac. Selecting that Mac as the execution location does not guarantee a local `state_5.sqlite` / history record. These chats are not currently supported by the local-file reader, and moving them into a sidebar project does not itself make their histories local. Supporting them requires a separate authenticated integration; kanbanana does not read the desktop app's login tokens. See [OpenAI's explanation of conversation sync and local file access](https://learn.chatgpt.com/docs/projects).

## What status can and cannot establish

- Running uses stored execution evidence. Background tasks are tracked beyond the parent's interim response. Both user-record and queued-attachment task notifications settle pending work; a subsequent parent report establishes delivery. Cold replay and incremental reads use the same classifier.
- Ordinary unfinished turns without a fresh signal for two minutes become unavailable; explicit background tasks have a one-day quiet limit. Quiet is never interpreted as delivery.
- Needs me detects structured questions/errors and conservative required-input text. Some native permission dialogs never reach the stored history and cannot be reliably detected.
- Ready to check means a response appears delivered, not that the implementation is correct or pushed to GitHub.
- Disabling monitoring retains existing cards with their last observation; it does not delete source or board data. Summaries from that provider are also paused.

## Outstanding wider-beta checks

A second physical Mac, cold-start navigation across supported provider versions, full submit → permission → resume → delivery/error sequences, sleep/wake across long runs, multiple displays and Stage Manager still need broader hands-on coverage. Synthetic tests cover source outages, schema errors, mixed history formats and state preservation; they are not substitutes for those checks. Add a dated observation to this file when a configuration is verified.
