# Changelog

## [0.4.15-beta.1](https://github.com/laurenceholt/kanbanana/releases/tag/v0.4.15-beta.1)

First downloadable public beta. App version 0.4.15, build 20, for Apple Silicon on macOS 14 or later.

- To do collects cards with open reminders across all statuses, including Dealt with. Open it with the checklist in Focus or on the full board.
- Existing To do notes become checkable reminders. Blank entries get an editable “Follow up” reminder. The upgrade backs up your board before conversion.
- The 58-second walkthrough shows the updated workflow.

## 0.4.14-beta.1 (previous candidate)

App version 0.4.14, build 19. Supersedes build 18 for MacBook Air testing.

- Open the same settings controls from the macOS menu, Command-comma, Help and the gear. See Integrations first, with separate Summaries and Data tabs.
- Keep early replies during startup and wait only for enabled apps. Show which apps are still being checked and the result for each one.
- Explain the first 14 days of local discovery, identify the Parking lot and provide a way back to the board.

## 0.4.13-beta.1 (previous candidate)

App version `0.4.13`, build `18`. Supersedes 0.4.10 for MacBook Air testing.

- Add checkable reminders to any card. Reminders remain visible on collapsed cards and keep the conversation from automatically parking.
- Offer opt-in OpenCode 2 monitoring, including local request history, agent replies, project grouping and links into OpenCode Desktop.
- Recognize Claude interruptions and confirmed background task stops. Ignore unrelated plugin metadata when checking conversation availability.

## 0.4.10-beta.1 (release candidate)

App version `0.4.10`, build `14`. Supersedes 0.4.9 for private acceptance testing.

- Recover from missed reader-process exit notifications without blocking reconnect, Retry or Quit indefinitely. Preserve projects, notes and card curation.
- Test natural exit and forced termination with the normal exit notification deliberately disabled.

## 0.4.9-beta.1 (release candidate)

App version `0.4.9`, build `13`. Prepared for private MacBook Air acceptance testing; no public download until that test passes.

- Collect the stability fixes since the earlier candidate: standard macOS activation and titlebar behavior, continued Codex history discovery, capacity-error explanations, and safeguards against launching obsolete upgrade backups.
- Make experimental ChatGPT monitoring explicitly opt-in, including upgrades from 0.4.8. Keep its existing cards and curation; do not claim complete ChatGPT status or summary support.
- Align the README, release checklist and test instructions with the actual supported desktop workflow.

## Earlier development changes

- Add limited ChatGPT discovery from the desktop app’s local catalog, with explicit unread-result and fresh activity signals, independent monitoring controls, and browser navigation. Unknown status remains unknown; message summaries and Needs me detection are unavailable. Version `0.4.8`, build `12`.

- Follow continued Codex history segments while preserving the original card identity and inherited requests. Previously these chats could remain on an old interruption after new work completed. Validate continuation metadata and exclude abandoned history beyond the recorded branch boundary. Version `0.4.7`, build `11`.

- Show Codex failed-turn explanations on Needs me cards, including “Model at capacity,” rather than discarding the error and showing only “Agent error.” Clear the failure when a later turn resumes or completes. Version `0.4.6`, build `10`.

- Restore the visible native window title and standard Mac app activation (Dock and Command-Tab), retaining the menu-bar controls. Remove the custom content drag handle. Version `0.4.5`, build `9`. Focus dragging was confirmed after disabling interfering JetKVM screen mirroring; see troubleshooting.

- Make the banana/title a direct window move handle in Focus and full views, independent of native titlebar drag initiation. Keep first-click activation protection off that handle. Version `0.4.4`, build `8`.

- Give Focus and full views a native macOS titlebar outside the SwiftUI content; remove the simulated titlebar spacing. Explicitly keep native movement and resizing enabled. Version `0.4.3`, build `7`.

- Keep window move/resize events in AppKit: protect covered-window activation clicks with a content-only shield instead of swallowing mouse sequences in the window dispatcher. Use native content bounds to exclude the titlebar and resize edges. App version `0.4.2`, build `6`.

- Explain local-only discovery during onboarding and on an empty board, including work on another Mac. Distinguish scanning, disabled monitoring, unreadable sources, filtered results, empty statuses and parked work.
- Add Help in Focus and full views, an illustrated user guide, and optional summary setup with a fictional example, API/billing links and explicit opt-in. Prepare app version `0.4.1`, build `5`.

## 0.4.0-beta.1 (release candidate)

- Prepare Developer ID signing and notarized ZIP/DMG packaging, with an Applications shortcut, Gatekeeper checks and SHA-256 checksums. App version is `0.4.0`, build `4`. Public binary release remains gated on Apple acceptance and independent-Mac testing.

- Move demo explanations into short overlay boxes beside the pointer, removing the bottom subtitle strip.

- Replace the demo soundtrack with beat-led electro/IDM, keeping the mix quiet and the full URL ending covered.

- Finish the demo with a centered repository URL over Projects; extend the music through the final frame.

- Replaced the slide-style demo with a continuous portrait Night-mode walkthrough, real control clicks, conversational subtitles and quiet electronica. Clarified the desktop and command-line integration boundary.

- Refresh the public README, launch checklist and contributor entry points. Replace demo content with coherent fictional projects; add reproducible captioned demo video production.
- Derive notarized archive filenames from the built app version and reject non-Developer-ID signing identities before building.

- Discover local agent-created top-level Codex chats and scheduled runs, including tasks without a saved project. Continue excluding internal subagents and reviews. Document the separate limitation for cloud-backed histories that execute on a local Mac.

- Replace Photos with Art details: 19 contemporary works from six artists, with documented artist releases, curated close-ups in original color, hourly rotation and a credited art picker. Existing appearance preferences carry over.
- Identify the current background with a small, linked artwork/artist/date caption at the bottom of Focus and full-board views.

- Recognize Claude background-task completions delivered as queued attachments, preventing finished conversations from remaining Running or Status unavailable after history replay.
- Park old conversations confirmed missing from a complete source inventory, preserving their history and notes while keeping genuine read failures visible.
- Ready to check and Needs me cards summarize the latest agent report, with separate request-history summaries and cached report excerpts.

- Add a compact, left-aligned banana mark and kanbanana title to Focus mode.
- Tighten the gap between project and conversation titles, and add a one-click Dealt with action to every card.
- Apply pipe backpressure during startup bursts so a busy interface cannot drop reader updates or misreport a size-limit failure.

## 0.3.0-beta.1

- Separate Core, Services and macOS app targets; Swift 6 concurrency checking.
- Independent provider workers, continuous freshness deadlines, bounded framing and orderly restart/shutdown.
- Typed partial observations preserve last known evidence through unreadable histories.
- Incremental JSONL parsing, cached SQLite results, changed-card updates and paged request history.
- Backed-up v1 migration separates durable notes/choices from recoverable observations and the daily usage ledger.
- Async repository writes, restore revision protection and cancellable summary scheduling.
- Synthetic `--demo` mode, shared Python/Swift protocol fixture, fault tests and documented source-only installation.

Source-only release; no paid developer membership is needed for a local build. Installed v2 documents require 0.3; portable exports remain v1. See recovery guidance before downgrading.

## 0.2.0-beta.1

First public source beta.

- Three board views: Focus, Projects and Columns; five workflow states, priorities, notes and recoverable parking.
- Direct summaries, opt-in cloud processing, project exclusions, daily attempt limits and Keychain deletion.
- Onboarding, provider switches, custom source locations, schema checks and clearer health messages.
- Rolling backups, validated export/restore and diagnostics that omit conversation content.
- A banana mark and more compact menu-bar counts; existing interface logo dimensions retained.
- Bundled, pinned Python runtime; local build and Developer ID/notarization scripts.
- MIT license, provenance notices, privacy/recovery documentation, synthetic previews and automated checks.

Native permission detection, older provider versions and remote-only coverage remain limited. See docs/COMPATIBILITY.md. This source release does not include a notarized download.
