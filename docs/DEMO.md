# Continuous app walkthrough

[Watch/download the MP4](media/kanbanana-demo.mp4) · [Subtitles](media/kanbanana-demo.vtt) · [Poster](media/demo-poster.png)

The video is **58 seconds, portrait 1080×1920, 30 fps, H.264/AAC**. It stays in Night mode, starts in Focus and ends in the full Projects view. The app fills the frame, with short callout boxes beside the pointer and quiet instrumental electronica with a pronounced drum beat and synth bass. The final Projects view holds for four seconds while a centered GitHub URL fades in over it. Music continues through the URL, fading only in the final 1.2 seconds. There are no slides, scene cuts, voiceover or theme changes.

## Feature order and interaction script

| Time | Continuous interaction | Callout note |
| --- | --- | --- |
| 0–4 s | Point to the Claude and Codex icons in Focus | Claude Code and Codex in one small window. |
| 4–8 s | Follow the status counts | See what’s running and what needs you. |
| 8–12 s | Scroll through Ready to check and back up | Scroll through the latest replies. |
| 12–15 s | Point to the walking routes title | Click a card to open the conversation. |
| 15–18 s | Star the release notes | Star a card to keep it at the top. |
| 18–21.5 s | Mark the release notes Dealt with | Finished with it? Mark it Dealt with. |
| 21.5–24.5 s | Click + on Compare walking routes | Something to do later? Click the + on the card. |
| 24.5–29.5 s | Type “Check Sunday trains” and click Add | Leave yourself a quick reminder. |
| 29.5–33 s | Show the reminder on the Ready to check card | It’s right on the card. The status stays put. |
| 33–37 s | Mark the result Dealt with | You can mark this round Dealt with… |
| 37–41 s | Click the To do checklist | …and still find it in To do. |
| 41–44.5 s | Show the same reminder alongside cards in other statuses | All your reminders, whatever the status. |
| 44.5–47.5 s | Tick the last reminder and watch the card leave To do | Tick it off to clear it from To do. |
| 47.5–50.5 s | Open Projects and widen the same window | Expand to see all your projects. |
| 50.5–54 s | Point to the first project goal | Each project has its own row and goal. |
| 54–58 s | Hold the board behind the centered URL | github.com/laurenceholt/kanbanana |

**To do** collects cards with one or more reminders. Each conversation keeps its status even when its last reminder is checked off.

Clicking a card normally opens its conversation. The walkthrough points to the title and stays in kanbanana because the fictional cards have no external destination.

## How the walkthrough is recorded

One persistent `BoardView` and `BoardStore` drive the 54-second interaction. The recorder uses the star, Dealt with buttons, reminder editor, checklist, checkbox and Projects button. It checks that adding a reminder leaves the status unchanged, that a Dealt with card stays in To do and that checking off its last reminder clears it from To do.

Only the offscreen board and its attached reminder editor are captured. The pointer, click rings and brief callouts are overlaid on the recording. The encoder holds the final frame for the four-second URL ending.

## Fictional data and privacy

`DemoData` supplies Pocket weather, Trail guide and Launch notes. All conversations and reports are invented. Summaries are prewritten examples; recording makes no API calls. Monitoring is disabled, credentials throw if accessed, and the board/preferences live in unique temporary storage that is removed afterwards. The installed app and its data are untouched.

Provider icons can be resolved from installed apps, as in kanbanana itself; otherwise its normal fallback is used. The window uses Night throughout, with no third-party background artwork.

## Desktop and command-line scope

The walkthrough follows a desktop workflow. Standalone Claude Code terminal sessions are not discovered without Desktop metadata. Local Codex CLI records can be included by the reader, but clicking still opens Codex Desktop; a terminal-only workflow has not been validated end to end. Cloud-backed Codex history is also outside the current reader. See [compatibility](COMPATIBILITY.md).

## Reproduce

Requirements: Apple Silicon Mac, Swift 6, a logged-in graphical macOS session, and FFmpeg/FFprobe on PATH. If you already use Homebrew, `brew install ffmpeg` supplies both. No third-party Python packages or generation credentials are needed to reuse the bundled soundtrack.

```zsh
zsh scripts/demo.zsh
```

`scripts/render-demo.swift` records the persistent app view to `.build/walkthrough/walkthrough-silent.mp4`, writes the callout transcript to `captions.json`, and saves inspection frames. `scripts/encode-demo.py` adds the bundled soundtrack, normalizes it to a quiet −28 LUFS target, checks that the soundtrack covers the full film, adds the centered URL overlay and opening/closing audio fades, and verifies the complete encoded file. Outputs in `docs/media/` are overwritten:

- `kanbanana-demo.mp4`: phone-oriented video with web fast-start.
- `kanbanana-demo.vtt`: accessible transcript with matching timing; the video itself shows local callouts.
- `demo-poster.png`: opening frame.

Edit the timeline, pointer coordinates, short notes and callout placement in the Swift renderer. The centered URL is drawn by `scripts/render-demo-ending.swift`; the encoder controls the four-second hold and overlay fade. Coordinates deliberately match the current real UI; recheck them after UI changes. Do not replace failed clicks with direct state mutations. The renderer checks that the actions worked. The app sources are unchanged by this recording setup.

Before posting, play the final file with sound and check the pacing and phone legibility. No download claim should precede a tested public artifact. Posting to X remains a separate, maintainer-approved action.

## Soundtrack and rights

[Media notes](media/README.md) include the music provenance and applicable rights. This walkthrough replaces the earlier landscape slide-style demo; that older version's artwork attribution/license remains applicable to copies from older commits.
