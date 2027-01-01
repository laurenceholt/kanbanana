# kanbanana 0.4.15 beta 1

**Apple Silicon · macOS 14 or later · build 20**

Keep track of local Claude Code, Codex and OpenCode conversations in a compact Mac window. See which jobs are running, which need an answer and which have a result to check.

## Install or upgrade

1. Download **kanbanana-0.4.15-arm64.dmg** under Assets. The ZIP contains the same app. GitHub’s source archives are for developers.
2. Quit any running copy with **⌘Q**. Open the DMG and drag kanbanana into Applications. Choose **Replace** if prompted. Your local board and saved Keychain settings stay in place.
3. Eject the disk image and open kanbanana from Applications. Allow the usual macOS first-open confirmation. If macOS blocks it, stop and report the warning.

## To do now collects your reminders

Click **+** on any card to add a reminder. Mark the result **Dealt with** if you’ve reviewed it. Click the checklist in Focus or beside the archive box on the full board to find your reminders. Tick the last one to clear that card from To do without changing its status.

Existing To do notes become reminders. A blank To do card gets an editable **Follow up** reminder. kanbanana backs up your board before conversion.

## Check Settings and discovery

Press **⌘,** (Command and comma). You should see **Integrations**, **Summaries** and **Data**. Click **Check again**. Each selected app should finish checking and show a count or status. The gear and the Help menu open the same controls.

The first scan looks back 14 days on this Mac. Finished conversations that have been quiet for seven days may already be in the **Parking lot**. Open the archive box, choose **Restore to board** on a card, then **Back to board**.

## Try it

Choose your providers on first launch or in **? → Settings → Integrations**. The board looks for local conversations active in the last two weeks. An empty board is normal on a Mac where you have no local jobs. Start a conversation on this Mac in Claude Desktop’s Code section, Codex Desktop or OpenCode 2. No API key is needed for monitoring.

- Click a card to open its conversation. The round check button moves it to Dealt with. A new request brings it back.
- Click **+** beside the star for a personal reminder. Tick its square checkbox when done. Reminders stay visible on collapsed cards and prevent automatic parking.
- OpenCode is opt-in. Its reader follows top-level conversations and recognizes active child agents. Session links open in OpenCode Desktop.
- Claude interruptions and confirmed task stops are now recognized. Monitoring also recovers from missed reader exits.

**Does it work with OpenRouter?** If you use OpenRouter through OpenCode 2, enable **OpenCode** in **Settings → Integrations**. kanbanana reads the session that OpenCode saves on this Mac. It has no direct OpenRouter connection and cannot import your OpenRouter activity. Optional summaries require an OpenAI API key.

## Limits and privacy

- The board stays on this Mac. Remote and cloud-only sessions can be missing even if the job runs here. Standalone Claude CLI sessions, Claude Chat and Cowork are outside this beta.
- Some approval prompts are absent from local records. Ready to check means the agent reported a result. You still decide whether it is finished.
- ChatGPT is an optional metadata-only experiment. It has limited status information and no message summaries.
- Paid OpenAI summaries use your own key and require opt-in. Existing summary settings apply to newly enabled coding providers. Project goals and card reminders stay local.

Report issues with app, provider and macOS versions. Keep conversation content, exports and API keys private.
