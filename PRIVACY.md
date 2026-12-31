# Privacy

kanbanana is a local macOS companion. It has no account system, analytics SDK, telemetry service or developer-operated backend.

## What it reads and saves

After onboarding, the selected integrations read local conversation metadata and histories from Claude Desktop Code, Codex and OpenCode, plus limited ChatGPT metadata from the desktop app’s local catalog. Source databases are opened read-only; native settings, permissions and conversations are not modified. Other products such as Claude Chat/Cowork are outside this beta's scope.

The local board stores conversation titles, identifiers, folder paths, user request text, summaries, project notes, assignments and manual states. The latest agent report, including human-facing questions from input tools, is also retained in the rebuildable observation cache (at most 20,000 characters per conversation). Full assistant-response history is not copied. Raw reports are omitted from portable exports and backups; their summaries can be included. Source histories may contain tool records needed to interpret execution; those records are not sent to the summary API.

`~/Library/Application Support/Agent Kanban/` contains:

- `board.json`: projects, notes, manual choices and settings.
- `observations.json`: rebuildable observations, up to 100 cached requests per conversation, the bounded latest agent report, and their summaries. Earlier requests can be fetched from the source.
- `summary-usage.json`: the daily summary-attempt ledger, retained across board restoration.
- `Backups/`: up to seven previous valid boards. At most one automatic backup per hour; restoration forces another backup.
- `Recovery/`: original files preserved during recovery. Older installations may also have a bounded `status-health.json` diagnostic log; current monitoring does not update it.

Board files use owner-only permissions, but are not independently encrypted. Your Mac's account access, FileVault and backup configuration determine protection at rest. macOS preferences store window and appearance choices. OpenAI keys are stored separately in macOS Keychain; exports never include them.

## Optional cloud processing

Cloud summaries are off until you explicitly enable them in Settings. Saving a key does not enable processing. When enabled, each request or latest agent report selected for summarization is sent to `https://api.openai.com/v1/responses`, with a short summarization instruction, your selected model and your API key for authorization. This includes text pasted into requests or quoted in agent reports. Treat anything in the selected text as eligible to be sent.

Project notes, card reminders, To do notes, source credentials and raw tool outputs are not part of the summary input. Human-facing questions from input tools are treated as agent reports; other tool arguments are not sent. Excluded projects and disabled providers are omitted from new summary work. Exclusion does not recall a request already sent or delete a cached summary.

The API request uses `store: false`. This does **not** promise zero retention: OpenAI's default abuse-monitoring retention can still apply. Consult [OpenAI's current data controls](https://platform.openai.com/docs/guides/your-data) and your account's terms. kanbanana cannot override that policy.

Latest requests and agent reports are summarized automatically. Ready to check and Needs me cards show report summaries; other states show the latest request summary. Request history continues to summarize your asks. Older unsummarized history is opt-in. Existing cached summaries may be refreshed after a summary-format update. A persistent daily attempt cap covers automatic summaries, history and refreshes. An attempt can retry once; prices depend on request length and model. OpenAI bills your API account directly.

## Other network activity

Opening a conversation invokes the native app's URL scheme. Source/credit/documentation links open only when clicked. Artwork images are bundled and never downloaded or generated at runtime. There is no automatic update checker in this beta.

Building from source downloads a pinned Python runtime from GitHub. Development tools and CI may also download their declared dependencies. These are build-time actions, not background app behavior.

## Export, diagnostics and deletion

Board exports and backups contain private cached request text, summaries (including report summaries) and notes; they are not complete exports of native conversation history. Do not attach them to public issues. Settings → Diagnostics exports only app/OS/provider versions, counts and a fixed connection-health vocabulary; no titles, IDs, paths, requests, notes, key or arbitrary error strings.

To remove the key, choose Settings → Delete saved key. To remove all local board data, quit kanbanana, remove `~/Library/Application Support/Agent Kanban/`, and remove the app if you no longer want it. Remove board exports wherever you saved them and account for your own system backups. Source conversations are unaffected. Relaunching an installed app can rediscover local sessions after onboarding.

## OpenCode (off by default)

When enabled, kanbanana reads the local OpenCode 2 database at `~/.local/share/opencode/opencode.db` in read-only mode. It uses session metadata, request text, visible reply text, questions and execution status. It does not use provider credentials, call an OpenCode server or install plugins. Existing OpenAI summary preferences and project exclusions apply to this source. Only user requests, visible replies and human-facing questions are eligible for summarization. Clicking a card opens a validated session link in OpenCode Desktop.

## Experimental ChatGPT integration (off by default)

Fresh installs and upgrades without an explicit experimental opt-in leave ChatGPT monitoring disabled. Opting in or out does not delete existing cards, notes or assignments. When enabled, the ChatGPT reader opens `~/.codex/sqlite/codex.db` read-only (or the configured Codex home). It reads catalog titles, conversation IDs, timestamps, source identity and async status, plus locally recorded active-turn timestamps when available. It does not read browser cookies, authentication credentials or ChatGPT message bodies, and makes no network requests. Account/user identifiers are used only to match active signals to the correct catalog entry; they are not placed on cards or sent to OpenAI. ChatGPT titles and metadata are stored in the local board cache like other cards. Clicking a ChatGPT card opens its canonical `https://chatgpt.com/c/…` URL. Disable ChatGPT monitoring in Settings at any time.
