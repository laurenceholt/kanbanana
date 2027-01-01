# Public launch

[Download 0.4.15 beta 1](https://github.com/laurenceholt/kanbanana/releases/tag/v0.4.15-beta.1) · [Installation and first launch](../README.md#get-started) · [User guide](USER-GUIDE.md)

## Supported first downloadable beta

- Apple Silicon, macOS 14 or later.
- Claude Desktop **Code** conversations with local Desktop metadata and readable transcripts.
- Codex Desktop conversations with supported local history, including top-level tasks outside saved projects.
- OpenCode 2 local conversations with opt-in monitoring and desktop session links.
- Optional OpenAI summaries with explicit consent and your own API key.
- ChatGPT monitoring remains an **off-by-default experiment**, outside the supported launch scope. No promise of complete cloud, remote, terminal-only or cross-Mac discovery. Intel builds are not provided.

## MacBook Air acceptance (build 20)

The tester confirmed the upgrade and reminder workflow after the full build 19 checklist. Adding a reminder leaves the card in its current status. Dealt with cards remain in To do until their last reminder is checked.

- [Tested source](https://github.com/laurenceholt/kanbanana/commit/f9538bf2b09123d8449827a592beb2274f91b2a9) passed [both GitHub checks](https://github.com/laurenceholt/kanbanana/actions/runs/53077520058).
- Signed and notarized disk image `kanbanana-0.4.15-arm64.dmg` has SHA-256 `a7cd193f3f7ff0a49fb85be6dc48a1cb6f74dc36acbce755785e198ee3e738c5`.
- The [58-second demo](DEMO.md) shows the reminder workflow from 0:22 to 0:47.

## Previous MacBook Air acceptance (build 19)

The tester reported that the [Air checklist](DOWNLOAD-TEST.md) passed for build 19. The exact macOS and provider versions and individual optional test results were not reported separately.

- Tested candidate commit [e42d3b3](https://github.com/laurenceholt/kanbanana/commit/e42d3b33b4d23d56c4cd1a6bd49954f10febbbfd) passed [both GitHub checks](https://github.com/laurenceholt/kanbanana/actions/runs/53056207850).
- Candidate disk image `kanbanana-0.4.14-arm64.dmg` has SHA-256 `4ea911ad0882782a35cedaa5a4345375ca0ad0a4d6bab00b10a0c6af59160b47`.

- [x] Download the candidate using the Air’s browser and install with normal Gatekeeper checks.
- [x] Open Settings with Command-comma and the gear. Verify the scan finishes, including when there are only parked cards.
- [x] Run a local test conversation on the Air, then verify discovery, delivery, exact navigation and a second round.
- [x] Verify Focus/Projects, move/resize, card reminders, project and To do notes, restart, and sleep/wake recovery.

Optional checks in the guide include summaries, provider combinations and OpenCode 2. Keep any diagnostics and conversation data private.
