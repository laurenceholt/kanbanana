# Using kanbanana

A small window for keeping up with your Claude Code, Codex and OpenCode conversations. Start work and reply in those apps; use kanbanana to see what's happening and remember your next move.

[Your first conversation](#your-first-conversation) · [The board](#using-the-board) · [Appearance](#appearance) · [AI summaries](#optional-ai-summaries) · [Missing conversations](#missing-conversations)

[Watch the one-minute overview](media/kanbanana-demo.mp4). The video and screenshots use fictional conversations. Your first board may be empty, and that's okay.

## Install on your Mac

On an Apple Silicon Mac running macOS 14 or later, [download the disk image](https://github.com/laurenceholt/kanbanana/releases/download/v0.4.15-beta.1/kanbanana-0.4.15-arm64.dmg). Quit any running copy, open the disk image and drag **kanbanana** to **Applications**. Eject the image and launch the app from Applications. [Release notes and checksums](https://github.com/laurenceholt/kanbanana/releases/tag/v0.4.15-beta.1)

## Your first conversation

**Use kanbanana on the Mac where your conversations are stored.** If all your work runs on a Mac Studio, installing kanbanana on your MacBook Air won't bring that work across. There is no cross-Mac board sync or cloud-history connection. An API key is unrelated to discovery.

1. Open kanbanana. On the welcome screen, choose the integrations you use: **Claude Desktop Code**, **Codex Desktop** or **OpenCode**, then click **Look for conversations**.
2. Watch for the names of the apps being checked. The first scan includes finished conversations active in the last 14 days. After seven quiet days a finished conversation may already be in the **Parking lot**. Choose **Restore to board** on a card to bring it back, or **Back to board** to leave the Parking lot.
3. If the board is empty, open Claude Desktop's **Code** section, Codex Desktop or OpenCode **on this Mac**. Start or continue a locally stored conversation, then return to kanbanana. It checks automatically; **Check again** requests another scan.
4. If no card appears, read the source status on the empty board and follow [Missing conversations](#missing-conversations). Starting a task on this Mac does not guarantee that its history is local: newer cloud-backed Codex histories are not supported.

Press **⌘,** (Command and comma), click the gear, or choose **? → Settings**. **Integrations** shows the current status for each app. Counts include parked conversations. **Off** means you’ve left that app unchecked. **No local sessions** means the app was checked but no local sessions were available. **Check again** repeats the scan. New activity appears automatically.

<img src="guide/integrations.png" width="540" alt="Integrations showing local counts for Claude and Codex alongside the switches for OpenCode and ChatGPT">

<img src="guide/empty-focus.png" width="300" alt="An empty Focus board explaining local discovery, working on another Mac, and checking integrations">

You can change the background or read Help while the board is empty. You do **not** need an API key to see cards, use projects, or track status.

Once a card appears, clicking its conversation title opens the conversation in its original app (ChatGPT opens in your browser). kanbanana doesn't start jobs or send replies for you.

## OpenCode

**Does it work with OpenRouter?** If you use OpenRouter through OpenCode 2, enable **OpenCode** in **Settings → Integrations**. kanbanana reads the session that OpenCode saves on this Mac. It has no direct OpenRouter connection and cannot import your OpenRouter activity. Optional summaries require an OpenAI API key.

Choose **? → Settings → Integrations → OpenCode**. OpenCode is optional on both fresh installs and upgrades. Your existing optional OpenAI summary settings apply.

- Each recent top-level conversation in the local OpenCode 2 database has one card. A session started from a terminal can appear if it writes to this same database. Clicking the card opens the session in OpenCode Desktop.
- Child agents stay with the parent conversation. A recent active child can keep the parent in Running. Stale shell job records alone cannot keep a conversation running.
- A successful finish normally goes to Ready to check. Detected questions, errors and interruptions appear in Needs me. Some permission prompts only appear in OpenCode. An unfinished run with no recent activity can show Status unavailable.
- Discovery uses the standard local database at `~/.local/share/opencode/opencode.db`. Remote-only sessions and other database locations are outside this integration.

## ChatGPT: experimental monitoring

This experiment is **off by default** and is not part of the supported downloadable beta. To try it, enable ChatGPT explicitly in Settings. Upgrading from 0.4.8 disables its previous automatic monitoring until you opt in; saved cards and your curation remain.

ChatGPT cards come from the local catalog maintained by the desktop app with bundle identity `com.openai.codex` (the app itself may be named ChatGPT). Keep that app open so its catalog can refresh. Installing kanbanana alone does not fetch your ChatGPT cloud history; an API key does not change that.

- Recent cataloged conversations appear as separate cards, initially under Ungrouped. Assign projects, star cards, add reminders, park them, and mark them Dealt with as usual.
- A fresh active-turn signal shows Running. An explicit unread-result signal shows Ready to check. Missing or old activity signals show Status unavailable; absence of activity is not proof of completion.
- ChatGPT does not provide local message history in this catalog, so kanbanana cannot show request/report summaries or detect questions and errors for Needs me. Open the card to read the conversation on chatgpt.com.
- A catalog timestamp change can reactivate a dealt-with card. Your reminders stay until you check them off.
- Retry rereads the catalog; it cannot force ChatGPT to publish a missing status. You can turn ChatGPT monitoring off independently in Settings.
- Catalog absence never deletes or retires an existing card. Source schema changes are reported as Unsupported format and leave your curation intact.

## Using the board

### Choose a view

- **Focus:** a narrow strip. Click a status icon/count to show its cards. The expanding arrows open Projects. The **?** menu opens Help and Settings.
- **Projects:** horizontal lanes group conversations by project, with the most recently active project first. Use the project chips to focus on one project; **All projects** also clears search.
- **Columns:** conversations sit under status headings, with project colors and symbols. The stack control groups cards from a project temporarily; expand a stack to see its individual conversations.

![Projects view with fictional conversations](projects-beta.png)

### What the states mean

| State | What to do |
| --- | --- |
| **Running** | The source records indicate work is in progress. |
| **Needs me** | A detected question, required input or interruption. Open the conversation to respond. Some native permission prompts cannot be detected. |
| **Ready to check** | The agent appears to have delivered a result. Open the conversation and check it. This doesn't certify correctness, passing tests, or a Git push. |
| **Dealt with** | You've handled this round. A new request brings the card back automatically. |
| **Status unavailable** | kanbanana cannot establish a current status. Retry rereads the source; it doesn't erase your notes or assignments. |

An empty **Ready to check** column does not mean no conversations were found. Check the other counts. An empty board after filtering offers **Clear filters**. If everything is parked, it offers **Open parking lot**.

### Keep track of your next move

- Click a card's **star** to keep it above other cards in lists.
- Click the **Dealt with** button at the bottom right after reviewing a result. Dealt with cards collapse. Their reminders stay visible.
- Click **+** beside the star on any card, type a reminder and press **Return**. Add as many as you need. Reminders stay visible even on collapsed cards. Click the text to edit it or tick its square checkbox to remove just that reminder. The round check button still moves the card to **Dealt with**.
- Use the card’s history control to see previous requests. Ready to check and Needs me show the latest agent report. Other states remind you of your request.

### To do

Click the **checklist** at the top left of Focus or beside the archive box on the full board. Each card with an open reminder appears once, with its current status. The number counts cards, even if one has several reminders. Focus includes all projects. The full view respects your search and project selection.

For example, add **Check Sunday trains** to a route comparison. You can leave it in Ready to check or mark the result Dealt with. Either way it stays in To do. A new request can move the card to Running without losing your reminder. Tick the last checkbox and the card leaves To do with its status unchanged.

<img src="guide/to-do.png" width="330" alt="To do showing reminders on two Dealt with cards and a Running card">

When upgrading, existing To do notes become reminders and cards previously in To do resume their underlying status. An old To do card without a note gets an editable **Follow up** reminder. The project goal stays separate.

### Organize projects

Open Projects view, then click the sliders button beside the project chips (**Manage projects**). Add or rename a project, write its near-term goal, and choose a symbol and color.

Drag a card onto a project chip or use its project assignment menu. A project can contain conversations from different folders and both apps. Each conversation remains its own card. Your manual assignment takes precedence over later automatic grouping.

### Park and restore

In the full board, the **archive-box** button opens the parking lot. Parked conversations stay recoverable; use their restore action to bring them back. Quiet cards normally park after seven days. Cards with open reminders skip automatic parking. If you park one manually, you can still find it in To do. A temporary source read failure does not itself park a card.

## Appearance

Click the **palette** button in either Focus or the full board.

1. Choose **Classic**, **Night**, **Brutalist**, or **Art details**.
2. For Classic, open **Classic colors → Background** to choose a color. **Cards & project headers** changes the paper color. Those color choices are visible in Classic; Night and the other themes have their own styling.
3. For Art details, choose **Art library…** to pick a work, or **Next artwork** to move on. Art rotates hourly. Click the credit at the bottom of the window for the source; the library includes artist and license links.

Your appearance choices are remembered on this Mac. No API key or image-generation subscription is needed; the artwork is bundled with the app.

## Optional AI summaries

Without AI, cards use local excerpts. With AI, kanbanana asks OpenAI to turn selected requests or agent reports into concise reminders.

| Fictional agent report | Example summary |
| --- | --- |
| “I've finished updating the forecast card. I added keyboard controls, fixed the drag targets, and ran the interaction tests…” | “Fixed drag targets and keyboard controls; interaction tests pass.” |

Summaries help you scan the board. They don't run your agents, verify the work, find missing conversations or sync another Mac.

### Set up a key

1. In Focus, choose **? → Set up summaries…**. You can also open **Settings → Summaries** from either view.
2. Click **Open API keys** and sign in to the [OpenAI API platform](https://platform.openai.com/api-keys). Choose your API project and create a new secret key. If API billing is not set up, use the **API billing** link. This is separate from a ChatGPT subscription. OpenAI's [official quickstart](https://developers.openai.com/api/docs/quickstart) explains API keys and billing.
3. Copy the complete secret key, return to kanbanana, paste it into **OpenAI API key**, and click **Save key**. Never paste it into a conversation or public issue.
4. Look for **API key saved in macOS Keychain**. The input clears deliberately: the stored key stays hidden. You do not need to paste it again every time you open Settings. Saving confirms storage, not that OpenAI has accepted a request yet.
5. Read the privacy explanation, choose your daily summary limit and any excluded projects, then turn on **Enable summaries**. Saving the key alone leaves summaries off.
6. Check the summary status below the controls. A real request establishes whether the key, billing and selected model work. If something fails, resolve the reported problem and use **Retry summaries**.

<img src="guide/summaries.png" width="550" alt="Summaries tab with API key and billing links and secure storage status">

**Costs and privacy:** selected request text and the latest agent report go directly from your Mac to OpenAI. Project goals and card reminders stay on your Mac. The default daily limit is 100 summary attempts; each can make up to two API calls. This is an attempt limit, not a dollar cap. Cost depends on your model and text length. Use the API platform's billing controls and usage reports as well.

Keep the default model unless you have a reason to change it. If you enter another model, click **Apply** and confirm that your API project has access. You can turn summaries off or delete the saved key at any time. Existing cached summaries may remain visible. Read [Privacy](../PRIVACY.md) for details and OpenAI data-handling links.

## Missing conversations

| What you see | What to check |
| --- | --- |
| Empty board on a new Mac | Are the conversations stored on a different Mac? Run kanbanana there. Boards do not sync. |
| No local sessions | Use Claude Desktop **Code**, a locally stored Codex conversation or OpenCode 2. Claude Chat/Cowork and standalone Claude Code CLI sessions are not discovered. |
| A Codex task runs on this Mac but never appears | Its history may be cloud-backed. That is not currently supported, even when the execution location is this Mac. Moving it into a project does not make its history local. |
| Monitoring off | Open Settings and enable at least one integration. |
| Not installed | Install/open the desktop app you intend to use on this Mac. Terminal-only workflows are not fully supported; see [Compatibility](COMPATIBILITY.md). |
| Access denied, unsupported format or updates paused | Open Settings for the source status. Check file access and whether a provider update changed its format. Use Retry after resolving the issue; see [Troubleshooting](TROUBLESHOOTING.md). |
| Older work is missing | Check the parking lot. Settings also offers **Find older conversations** to scan beyond the initial two-week window. |
| Some cards are missing | Clear the project/search filters and check all status counts and the parking lot. |
| The key field is empty | Read the Keychain status. A saved key is intentionally hidden. Adding a key does not affect discovery. |

## Closing, updating and getting help

Drag the native **title bar** to move the window. Drag a window edge or corner to resize it; Focus and the full board remember their sizes separately.

kanbanana appears in the Dock and in Command-Tab, as well as the menu bar.

Closing the window keeps monitoring running. Click the banana/counts in the macOS menu bar to reopen it. **Settings → Quit kanbanana** stops the app; open kanbanana again to restart.

Updates come from [GitHub Releases](https://github.com/laurenceholt/kanbanana/releases); there is no automatic updater. Quit kanbanana before replacing the app. Keep `~/Library/Application Support/Agent Kanban/` so your board, project notes and preferences survive.

**Settings → Data** offers **Export board**, **Restore**, and **Diagnostics**. Exported boards contain private text; keep them private. When reporting a problem, include the app, provider and macOS versions and sanitized diagnostics rather than conversation histories or keys. See [recovery instructions](TROUBLESHOOTING.md).
