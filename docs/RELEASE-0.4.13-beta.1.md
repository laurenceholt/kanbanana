# kanbanana 0.4.13 beta 1

**Apple Silicon · macOS 14 or later · build 18**

Keep track of local Claude Code, Codex and OpenCode conversations in a compact Mac window. See which jobs are running, which need an answer and which have a result to check.

## Install or upgrade

1. Download **kanbanana-0.4.13-arm64.dmg** under Assets. The ZIP contains the same app. GitHub’s source archives are for developers.
2. Quit any running copy via **? → Settings → Quit**. Open the DMG and drag kanbanana into Applications. Choose **Replace** if prompted. Your local board and saved Keychain settings stay in place.
3. Eject the disk image and open kanbanana from Applications. Allow the usual macOS first-open confirmation. If macOS blocks it, stop and report the warning.

## Try it

Choose your providers on first launch or in **? → Settings → Integrations**. The board looks for local conversations active in the last two weeks. An empty board is normal on a Mac where you have no local jobs. Start a conversation on this Mac in Claude Desktop’s Code section, Codex Desktop or OpenCode 2. No API key is needed for monitoring.

- Click a card to open its conversation. The round check button moves it to Dealt with. A new request brings it back.
- Click **+** beside the star for a personal reminder. Tick its square checkbox when done. Reminders stay visible on collapsed cards and prevent automatic parking.
- OpenCode is opt-in. Its reader follows top-level conversations and recognizes active child agents. Session links open in OpenCode Desktop.
- Claude interruptions and confirmed task stops are now recognized. Monitoring also recovers from missed reader exits.

## Limits and privacy

- The board stays on this Mac. Remote and cloud-only sessions can be missing even if the job runs here. Standalone Claude CLI sessions, Claude Chat and Cowork are outside this beta.
- Some approval prompts are absent from local records. Ready to check means the agent reported a result. You still decide whether it is finished.
- ChatGPT is an optional metadata-only experiment. It has limited status information and no message summaries.
- Paid OpenAI summaries use your own key and require opt-in. Existing summary settings apply to newly enabled coding providers. Project goals, To do notes and card reminders stay local.

Report issues with app, provider and macOS versions. Keep conversation content, exports and API keys private.
