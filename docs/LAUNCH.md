# Public launch checklist

The source repository is public. Build 19 passed its MacBook Air checklist. **0.4.15 (build 20)** updates To do and needs a short upgrade and reminder check before publishing.

## Supported first downloadable beta

- Apple Silicon, macOS 14 or later.
- Claude Desktop **Code** conversations with local Desktop metadata and readable transcripts.
- Codex Desktop conversations with supported local history, including top-level tasks outside saved projects.
- OpenCode 2 local conversations with opt-in monitoring and desktop session links.
- Optional OpenAI summaries with explicit consent and your own API key.
- ChatGPT monitoring remains an **off-by-default experiment**, outside the supported launch scope. No promise of complete cloud, remote, terminal-only or cross-Mac discovery. Intel builds are not provided.

## Candidate preparation

- Use the signed, notarized build 20 artifacts and verify GitHub checks on the exact candidate commit.
- Keep the download in a draft until the Air upgrade check passes. Confirm the former notes appear in To do and completing the final reminder leaves the status unchanged.
- The [58-second demo](DEMO.md) shows the new reminder workflow from 0:22 to 0:47.

## Previous MacBook Air acceptance (build 19)

The tester reported that the [Air checklist](DOWNLOAD-TEST.md) passed for build 19. The exact macOS and provider versions and individual optional test results were not reported separately.

- Tested candidate commit [e42d3b3](https://github.com/laurenceholt/kanbanana/commit/e42d3b33b4d23d56c4cd1a6bd49954f10febbbfd) passed [both GitHub checks](https://github.com/laurenceholt/kanbanana/actions/runs/53056207850).
- Candidate disk image `kanbanana-0.4.14-arm64.dmg` has SHA-256 `4ea911ad0882782a35cedaa5a4345375ca0ad0a4d6bab00b10a0c6af59160b47`.

- [x] Download the candidate using the Air’s browser and install with normal Gatekeeper checks.
- [x] Open Settings with Command-comma and the gear. Verify the scan finishes, including when there are only parked cards.
- [x] Run a local test conversation on the Air, then verify discovery, delivery, exact navigation and a second round.
- [x] Verify Focus/Projects, move/resize, card reminders, project and To do notes, restart, and sleep/wake recovery.

Optional checks in the guide include summaries, provider combinations and OpenCode 2. Keep any diagnostics and conversation data private.

## Publish only after acceptance

1. Merge the tested candidate source and create a release tag at the exact tested source commit. Never move an existing tag.
2. Publish the prepared GitHub prerelease with the tested DMG, ZIP, checksums and limitations.
3. Replace README source-only wording with working download and installation links.
4. Check the repository, download and help links while signed out.
5. Review the 58-second demo for accuracy; retain its fictional data and desktop-only scope. Refresh images or video only if they misrepresent the candidate.
6. Review the final X post and media with Laurence, then publish only on his instruction.

## Draft X copy for the downloadable beta

> I made kanbanana to keep up with Claude Code, Codex and OpenCode. It shows what's running, what came back, and what needs me. A little Mac window with projects and reminders.
>
> Open source. Free macOS beta for Apple Silicon.
> https://github.com/laurenceholt/kanbanana

This remains draft copy. It is not a posted announcement. Do not promise every chat, ChatGPT support, or terminal-only coverage. Collect sanitized diagnostics and reproducible issues after launch.
