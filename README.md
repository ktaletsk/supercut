# supercut

> **Long video → short highlight reel, locally.** Drop in a workshop
> recording, a meeting, a lecture, or a YouTube URL; get back a single
> MP4 of the highlights at the length you want.

[![AI Agent Skill](https://img.shields.io/badge/AI%20Agent-Skill-blueviolet)](https://skills.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

For sharing the gist of a 75-minute workshop in 8 minutes. For pulling
the decision moments out of a 2-hour meeting. For turning a lecture
recording into a teaser. Everything stays on your machine.

## Try it in 2 minutes

```bash
npx skills add ktaletsk/supercut -g
cd /path/to/working/dir          # outputs land here
# then in your AI agent:
/supercut ~/Downloads/long-recording.mp4 8m
```

The agent will:

1. extract audio with ffmpeg (16 kHz mono WAV)
2. transcribe with [parakeet-mlx](https://github.com/senstella/parakeet-mlx) via `uvx` (Apple Silicon native, English; no local venv created)
3. read the transcript, pick 5–12 informative segments under your length budget
4. re-encode and concatenate them into `video.mp4`
5. leave the transcript behind so you can re-cut without re-transcribing

You'll see a segment table before it cuts, so you can interrupt if
something looks off. No length given → the agent picks a sensible
default for the source length and explains why.

> **Did it work for you?** [Star the repo](https://github.com/ktaletsk/supercut),
> open an issue with a story, or submit a PR with a recipe that worked
> for your content type.

## Who this is for

**Great fit for:**
- engineers who get sent recordings of meetings they couldn't attend
- managers who want to share workshop highlights without making people watch the full thing
- speakers who want a short clip from their own talks
- anyone with a 90-minute Zoom call that has 10 minutes of substance

**Probably not for:**
- highly visual content where the point is to watch every frame (live coding without narration, dance, sports)
- multi-language content (parakeet is English-only; whisper fallback is available but not as fast)
- content under 5 minutes (just watch it)
- content where you need word-perfect attribution (the segment boundaries are sentence-aligned, but the picks are heuristic)

## Why this exists

The default for "make me a highlight reel" is to upload your video to a
cloud service and pay $20/month. That works, but:

- you're handing over private internal recordings
- the LLM behind the scenes is picking moments without your supervision
- you can't easily re-cut at a different length
- you can't direct it ("emphasize the demo, skip the Q&A")

This skill is the local-first version. The agent does the picking; you
direct it; nothing leaves your machine.

| | Cloud highlight tool | supercut |
|---|---|---|
| Where the video lives | Their servers | Your machine |
| Transcript model | Theirs (often opaque) | Parakeet (open weights) or Whisper |
| Re-cut at different length | Re-upload | One command, transcript already cached |
| "Skip Q&A, emphasize the demo" | Limited | Plain English to your agent |
| Speaker labels | Sometimes | Yes if you have a Zoom transcript; ask for WhisperX otherwise |

## Battle-tested

Built and tested on a 75-minute internal Anaconda workshop on
spec-driven development — produced a 9:32 cut at 25 MB with 9
segments, including the opening pitch, three demo moments, and the
closing thesis. End-to-end runtime on an M-series Mac: about 4 minutes.

## How it works

The skill is a directed pipeline with checkpoints:

```
input (path or URL)
  ↓
[Phase 1] resolve, stage, ffprobe duration
  ↓
[Phase 2] ffmpeg → audio.wav (16 kHz mono PCM)
  ↓
[Phase 3] uvx parakeet-mlx → transcript.{srt,vtt,txt,json}
  ↓
[Phase 4] agent reads transcript, picks 5–12 segments under budget
  ↓
[Phase 5] scripts/cut.sh re-encodes each segment, concatenates
  ↓
video.mp4 (≤ requested length)
```

The non-mechanical step is **Phase 4**. That's where the agent's
judgment goes; the rest is plumbing. See [`references/highlight-heuristics.md`](references/highlight-heuristics.md)
for the scoring rubric.

## Installation

The default path is the **Skills CLI** (`npx skills`). You need
[Node.js](https://nodejs.org/) for `npx`, plus on the Python/ffmpeg
side:

- `ffmpeg` (and `ffprobe`) — `brew install ffmpeg` on macOS
- `uv` — `curl -LsSf https://astral.sh/uv/install.sh | sh` (the skill
  uses `uvx` to run ASR ephemerally — no local virtualenv to manage)
- A Mac with Apple Silicon for the parakeet-mlx default (whisper
  fallback works elsewhere)
- For YouTube / Vimeo URLs: nothing extra; the skill runs `uvx yt-dlp`
  on demand

### Recommended: `npx skills`

**All projects (global / user-level):**

```bash
npx skills add ktaletsk/supercut -g
```

**This repository only (from inside the project):**

```bash
npx skills add ktaletsk/supercut
```

To update later: `npx skills update` (add `-g` for global). Browse more
skills at [skills.sh](https://skills.sh/).

### Manual: `git clone`

**Personal skill (all projects)**

```bash
mkdir -p ~/.claude/skills
git clone https://github.com/ktaletsk/supercut ~/.claude/skills/supercut
```

**Project skill (specific project)**

```bash
mkdir -p .claude/skills
git clone https://github.com/ktaletsk/supercut .claude/skills/supercut
```

## Usage

Start a session:

```
/supercut <path-or-url> [<length>]
```

Examples:

```
/supercut ~/Downloads/workshop.mp4 8m
/supercut https://example.com/talk.mp4 5min
/supercut https://www.youtube.com/watch?v=XXXX 10:00
/supercut ./meeting.mov                       # picks a default length
/supercut ./talk.mp4 6m only the demo, skip Q&A
```

The trailing free text is treated as **focus instructions** — pass
"emphasize the demo", "only the technical sections", "favor decision
moments over status updates", and so on.

If you already have a transcript (Zoom, an existing `.srt`, etc.) in
the working directory, the skill will use it instead of re-transcribing.

## Output

After a successful run the working directory contains:

| File | What it is |
|---|---|
| `video.mp4` | The supercut. The artifact you came for. |
| `transcript.srt` | Full transcript with timestamps. Re-usable for new cuts. |
| `transcript.json` | Word-level timings, in case you want surgical edits. |
| `audio.wav` | The 16 kHz extract. Safe to delete. |

No local virtualenv is created — `uvx` runs ASR from uv's global cache
(`~/.cache/uv`).

The agent prints absolute paths and the segment list it chose.

## Customization

### Steer the picks

The agent reads natural language. Try:

- "Emphasize the live demo, give it more time than the framing"
- "Skip everything before the 20-minute mark"
- "Include only the parts where Anil is on screen"
- "Keep the closing intact, even if it goes over budget by 15 seconds"

### Change the model

The default is `parakeet-mlx` (Apple Silicon, English). To switch:

- "Use whisper instead" — falls back to `openai-whisper` or
  `faster-whisper`
- "Use WhisperX with diarization" — installs WhisperX + pyannote (you
  need a HuggingFace token)
- "Use the existing transcript" — skips ASR entirely; uses whatever
  `.srt` / `.vtt` / Zoom transcript is in the directory

### Change the encoder profile

By default the cut is 1280-wide H.264 CRF 23 + AAC 128k. To override,
edit `scripts/cut.sh` or just tell the agent:

- "Keep the original resolution"
- "Compress harder, I'll be sharing this on Slack"

## Files

```
supercut/
├── SKILL.md                              # main skill instructions (the agent reads this)
├── scripts/
│   └── cut.sh                            # re-encode + concat helper
├── references/
│   ├── ffmpeg-recipes.md                 # alt ffmpeg invocations
│   ├── transcript-formats.md             # parsing SRT/VTT/Zoom
│   └── highlight-heuristics.md           # extended scoring rubric
├── README.md                             # this file
└── LICENSE
```

## Compatibility

This skill uses the open [Agent Skills](https://skills.sh) standard.

**Tested:**
- Claude Code (`~/.claude/skills/`) on macOS arm64

**Expected to work with compatible Agent Skills environments, but not
fully validated here:**
- Cursor (`.cursor/skills/`)
- VS Code, GitHub Copilot, and other compatible agents

## Acknowledgments

- [parakeet-mlx](https://github.com/senstella/parakeet-mlx) — fast English ASR on Apple Silicon
- [NVIDIA Parakeet TDT](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2) — the underlying model
- ffmpeg — the workhorse
- The [learn-codebase](https://github.com/ktaletsk/learn-codebase) skill, whose layout this borrows

## License

MIT
