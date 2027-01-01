<p align="left"><img src="Resources/Branding/banana.png" width="48" alt=""></p>

# kanbanana

**Keep up with your agents in one little Mac window.**

Several conversations running in Claude Code, Codex and OpenCode. A few have finished. One needs an answer. You’ve forgotten what you asked the others to do.

kanbanana puts those conversations on one board. See what needs you, read a short reminder, and jump back into the right app. It lives in your menu bar, with a narrow **Focus** window that fits beside your work.

**[Download kanbanana for Mac (.dmg)](https://github.com/laurenceholt/kanbanana/releases/download/v0.4.15-beta.1/kanbanana-0.4.15-arm64.dmg)** · Apple Silicon · macOS 14 or later

Free, open-source beta 0.4.15. Signed and notarized. [Installation](#get-started) · [Release notes, ZIP and checksums](https://github.com/laurenceholt/kanbanana/releases/tag/v0.4.15-beta.1)

[Watch the 58-second walkthrough](docs/media/kanbanana-demo.mp4) · [User guide](docs/USER-GUIDE.md) · [Build it locally](#build-from-source) · [Compatibility](docs/COMPATIBILITY.md) · [Privacy](PRIVACY.md)

<img src="docs/focus-beta.png" width="300" alt="Focus mode showing fictional Pocket weather, Trail guide and Launch notes conversations with short agent reports">

*Screenshots and demo use fictional conversations.*

## A small place to pick up the thread

- **See what came back.** Ready to check shows the agent’s latest report; Needs me highlights a detected question or interruption. Other states remind you of your latest request.
- **Keep your next move.** Use the **+** next to the star to add a checkable reminder to any card. The checklist icon opens **To do**, which gathers those cards across all statuses. Even after you mark the result Dealt with, your reminder stays on the card.
- **Think in projects.** Group conversations across apps and multiple folders. Add a project goal. Your manual assignments stay put.
- **Remember the conversation.** Expand the request history to retrace what you asked, one request at a time.
- **Use the space you have.** Focus is a thin strip; Projects adds horizontal lanes; Columns puts everything on one board.

kanbanana monitors and organizes existing conversations. Start work, reply and review the actual output in Claude, Codex or OpenCode. Clicking a card opens its native conversation; ChatGPT cards open the conversation on chatgpt.com.

## Get started

1. [Download the disk image](https://github.com/laurenceholt/kanbanana/releases/download/v0.4.15-beta.1/kanbanana-0.4.15-arm64.dmg) and open it. Quit any running copy of kanbanana first.
2. Drag **kanbanana** into **Applications**. Choose **Replace** if you’re upgrading.
3. Eject the disk image, then open **kanbanana** from Applications. [Choose your apps and see your first cards](#first-launch).

Use kanbanana on the Mac where your Claude Code, Codex or OpenCode conversations are stored. It does not sync work from another Mac or read cloud-only histories. An empty first board is possible: the [getting-started guide](docs/USER-GUIDE.md#your-first-conversation) explains how to find your first conversation. No API key is needed for discovery or local excerpts.

The **?** Help menu in Focus and the full board links to [background and appearance controls](docs/USER-GUIDE.md#appearance), [optional summary setup](docs/USER-GUIDE.md#optional-ai-summaries), and [missing conversations](docs/USER-GUIDE.md#missing-conversations).

### Build from source

You need an **Apple Silicon Mac**, **macOS 14+**, and **Swift 6+** (Xcode 16 or newer, or its command line tools). At least one supported provider is needed for live monitoring. No paid Apple Developer membership or API key is needed for a local build.

```zsh
# If Apple's command line tools are not installed:
xcode-select --install
```

After the tools finish installing:

```zsh
git clone https://github.com/laurenceholt/kanbanana.git
cd kanbanana
swift --version
zsh scripts/build.zsh
open dist/kanbanana.app
```

The build downloads a pinned, checksum-verified Python runtime and bundles it inside the app. You don’t need a separate Python installation to run it. Drag the resulting `dist/kanbanana.app` into Applications if you want to keep it there. Quit an existing copy before replacing it.

**Prefer to ask your coding agent?**

> Clone https://github.com/laurenceholt/kanbanana. Read AGENTS.md and README.md, verify the macOS and Swift requirements, run the Swift and Python tests, then build with `zsh scripts/build.zsh` and open `dist/kanbanana.app`. Preserve any existing kanbanana data. Do not change provider permissions or read my API key.

### First launch

1. Choose which providers to monitor **on this Mac**. kanbanana looks for locally available conversations active in the last two weeks, including completed ones. If none exist here, the board explains how to get started.
2. Press **⌘,** (Command and comma) or click the gear. **Integrations** shows which apps are being checked and how many conversations each has found. **Check again** repeats the scan.
3. Finished conversations can go straight to the **Parking lot** after seven quiet days. Open the archive box and choose **Restore to board** on any card you want back.
4. Open **Focus** to work through Ready to check, or **Projects** to work project by project.
5. To try optional cloud summaries, open **Settings → Summaries**. Until then, cards show local excerpts.

The banana and counts in the menu bar reopen the window. Closing the window keeps monitoring running; **Settings → Quit kanbanana** stops the app. Double-click the app to restart.

## Supported conversations

| Provider | Supported now |
| --- | --- |
| Claude Desktop | The **Code** section, using locally available session records. Chat and Cowork are outside this beta’s scope. |
| Codex Desktop | Locally stored top-level conversations, including local tasks outside saved projects and scheduled runs. |
| OpenCode 2 | Opt in under **Settings → Integrations**. Local top-level sessions with request history, status and replies. [Details](docs/USER-GUIDE.md#opencode). |

**Does it work with OpenRouter?** If you use OpenRouter through OpenCode 2, enable **OpenCode** in **Settings → Integrations**. kanbanana reads the session that OpenCode saves on this Mac. It has no direct OpenRouter connection and cannot import your OpenRouter activity. Optional summaries require an OpenAI API key.

**What about terminal users?** Standalone Claude Code CLI sessions are not discovered: the Claude reader needs Desktop Code session metadata. The Codex reader includes local CLI records when they use the supported database/history format, but cards open Codex Desktop, not a terminal. A terminal-only workflow is not end-to-end validated or a supported launch promise.

**Experimental ChatGPT monitoring is off by default and outside the supported beta.** You can opt in through Settings; it is metadata-only. Keep the desktop app open so its local catalog can refresh. This does not connect kanbanana directly to your cloud account, import browser-only history, or grant access through an API key. Missing status is never treated as completion. [Details](docs/USER-GUIDE.md#chatgpt-experimental-monitoring).

**A task running on your Mac can still have cloud-backed history.** Those newer Codex conversations are not currently captured by the local-file reader. Remote/SSH/cloud-only work also has no completeness guarantee. Intel builds are not provided.

These integrations read private local file formats, which can change when the source apps update. The macOS 14 minimum is a build target; physical testing is more limited than CI coverage. [Exact evidence, versions and limitations →](docs/COMPATIBILITY.md)

## Three views, one board

**Focus** shows one status as a flat list. **Projects** groups cards into horizontal lanes. **Columns** mixes projects within each status, with optional temporary project stacks. Focus’s expand arrows open Projects.

![Projects view with fictional conversations](docs/projects-beta.png)

| State | What it means |
| --- | --- |
| Running | The source has recent execution evidence, including tracked background tasks. |
| Needs me | A detected question, required approval, error or interruption. Some native permission waits are not visible to the reader. |
| Ready to check | The agent appears to have delivered. It does not certify correctness, tests or a Git push. |
| Dealt with | Your acknowledgement of this round. A new request reactivates the card. |
| Status unavailable | The app cannot establish the current state. Retry rereads the source; your notes and assignments are preserved. |

**To do** counts cards with open reminders. Each card still has its own status. Tick its last reminder to clear it from To do.

Quiet cards normally move to the parking lot after seven days unless they have open reminders. The full board’s archive-box button lets you find and restore parked cards. A temporary read failure never triggers automatic parking.

## Local by default

There is no kanbanana account, telemetry service or developer-operated backend. Native source records are read-only. Project goals, card reminders and assignments belong to kanbanana and never modify Claude, Codex or OpenCode.

**Optional OpenAI summaries:** save your own API key in Settings, then explicitly enable summaries. Saving a key alone does not enable them. Selected requests and latest agent reports go directly to OpenAI, billed to your API account. A ChatGPT subscription does not include API credit. Keys stay in macOS Keychain; project goals and card reminders stay local.

You can choose the model, exclude projects and set a daily attempt limit. The default is 100 attempts; each can retry once. This is an attempt cap, not a dollar budget. [Full privacy, retention and cost controls →](PRIVACY.md)

Your board lives in `~/Library/Application Support/Agent Kanban/` (the historical name preserves existing installations). **Settings → Data** includes **Export board**, **Restore**, **Open data folder** and **Diagnostics**. Seven rotating backups are kept locally. Board exports contain private text; use sanitized Diagnostics when reporting a problem. [Recovery and troubleshooting →](docs/TROUBLESHOOTING.md)

## Make it yours

Choose Classic, Night, Brutalist or Art details. Project symbols and saturated color strips help you distinguish cards. Art details rotates through 19 licensed contemporary works, with a small artist credit and source link. All images are bundled locally. [Artwork and credits →](Resources/Art/README.md)

## Build, test and contribute

The app has three Swift targets: pure board rules in **Core**, persistence and integrations in **Services**, and the **macOS interface**. The Python reader has separate adapters, parsers and worker supervision. [Architecture →](docs/ARCHITECTURE.md)

```zsh
swift test -Xswiftc -warnings-as-errors
zsh scripts/fetch-runtime.zsh
.build/runtime/python/bin/python3 -I -B -m unittest discover -s tests -v
zsh scripts/build.zsh
zsh scripts/audit.zsh
```

To explore without connecting to your conversations:

```zsh
swift run AgentKanban --demo
```

Demo mode uses fictional data, temporary storage/preferences and disabled monitoring, Keychain and summary services. Changes are discarded when you quit. Generate screenshots with `zsh scripts/previews.zsh`, or the video with `zsh scripts/demo.zsh` (requires FFmpeg). [Demo production notes →](docs/DEMO.md)

[Contributing](CONTRIBUTING.md) · [Release checklist](docs/RELEASING.md) · [Launch checklist](docs/LAUNCH.md) · [Changelog](CHANGELOG.md) · [Security reports](SECURITY.md)

Independently developed; not affiliated with Anthropic or OpenAI. Source code and the generated banana mark use the [MIT license](LICENSE). Artwork and bundled runtime components retain their [separate licenses](THIRD_PARTY_NOTICES.md).
