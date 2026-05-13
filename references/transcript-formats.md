# Transcript formats

How to read the transcripts you'll encounter, and which one to prefer.

## Priority order

1. **Existing human-edited transcript** the user dropped in
2. **Zoom-provided transcript** (named speakers, sentence-level)
3. **parakeet-mlx SRT/VTT** (no speakers, but accurate timestamps)
4. **whisper SRT** (multilingual fallback)
5. **WhisperX** (whisper + pyannote diarization — only on request)

If 1 or 2 exist and look complete, **don't run ASR**. Use them.

## SRT (the canonical format for cuts)

```
1
00:00:00,240 --> 00:00:06,800
Or um we started looking at your spec driven development workshop wiki, Anil.

2
00:00:06,800 --> 00:00:13,680
And we're just kind of like we were going through that this afternoon.
```

- Comma-separated milliseconds, not period
- Indexed from 1
- Sentence-aligned by the ASR — use the SRT timestamps directly when
  picking cut boundaries; they already start at the beginning of a
  spoken sentence and end at silence

## VTT

Same content as SRT, period-separated:

```
WEBVTT

00:00:00.240 --> 00:00:06.800
Or um we started looking at your spec driven development workshop wiki, Anil.
```

Don't bother converting between SRT and VTT — pick whichever the ASR
emits and stick with it.

## parakeet-mlx JSON

```json
{
  "text": "...",
  "segments": [
    {
      "start": 0.24,
      "end": 6.8,
      "text": "Or um we started looking at your spec driven...",
      "words": [
        { "word": "Or", "start": 0.24, "end": 0.36 },
        { "word": "um", "start": 0.36, "end": 0.5 },
        ...
      ]
    },
    ...
  ]
}
```

Use this only when you want **word-level cut precision** — for example,
if you want to start a clip on a specific keyword inside a sentence.
99% of the time the SRT segment boundaries are good enough.

## Zoom transcript (machine-readable, not standardized)

Zoom transcripts arrive in a flat text format like:

```
Anil Kulkarni
Anil Kulkarni
00:00:53
I yeah, I know we have a bunch of time, so very quickly...
I'm part of the Gen AI Tools team.

Russell Keith-Magee
Russell Keith-Magee
00:07:52
well, I mean, I'll kick off...
```

Pattern:
- Speaker name, repeated twice (don't ask)
- Timestamp `HH:MM:SS` on its own line
- One or more lines of text
- Blank line between speaker turns

A pragmatic parser:

```python
import re
from pathlib import Path

def parse_zoom(p: str | Path):
    blocks = []
    name = ts = None
    body = []
    for raw in Path(p).read_text().splitlines():
        line = raw.strip()
        if not line:
            continue
        if re.fullmatch(r"\d{2}:\d{2}:\d{2}", line):
            ts = line
            continue
        # Heuristic: first time we see a name, second time it repeats
        if not body and (name is None or line == name):
            if line == name:
                continue  # the duplicate
            # save previous block
            if name and ts and body:
                blocks.append({"speaker": name, "ts": ts, "text": " ".join(body)})
            name, ts, body = line, None, []
            continue
        body.append(line)
    if name and ts and body:
        blocks.append({"speaker": name, "ts": ts, "text": " ".join(body)})
    return blocks
```

Treat the Zoom timestamps as **start times**. End time = start of the
next block. For pickle-perfect alignment with the audio, cross-reference
with the parakeet SRT — Zoom's timestamps are sometimes off by 1–2s.

## When in doubt

Pick segments using the human/Zoom transcript for **what to include**,
and use the parakeet SRT for **exact start/end timestamps** to feed
ffmpeg. They complement each other.
