# ffmpeg recipes

Fallback invocations for when `scripts/cut.sh` is unavailable or fails.

## Extract audio for ASR

```bash
ffmpeg -y -i input.mp4 -ac 1 -ar 16000 -vn -c:a pcm_s16le audio.wav
```

- `-ac 1` mono
- `-ar 16000` 16 kHz — what parakeet-mlx and whisper expect natively
- `-vn` skip video
- `-c:a pcm_s16le` uncompressed; avoids ASR loader bugs with some AAC streams

## Cut a single segment

```bash
ffmpeg -y -ss <start> -i input.mp4 -t <duration> \
  -vf "scale=1280:-2" \
  -c:v libx264 -preset veryfast -crf 23 \
  -c:a aac -b:a 128k -ar 48000 \
  -movflags +faststart \
  segment.mp4
```

Why we re-encode instead of `-c copy`:
- `-c copy` cuts to the nearest keyframe before `-ss`, which can drift
  several seconds and cut mid-sentence.
- Re-encoding at `veryfast`/CRF 23 is fast (real-time-ish) and gives
  exact-frame cuts.

## Concatenate segments

Build a concat list:

```
file '/abs/path/seg_00.mp4'
file '/abs/path/seg_01.mp4'
file '/abs/path/seg_02.mp4'
```

Then:

```bash
ffmpeg -y -f concat -safe 0 -i list.txt -c copy out.mp4
```

`-c copy` is safe here because all segments share encoding parameters
(we just re-encoded them).

If you see "Non-monotonic DTS" warnings, they are usually harmless. If
the output stutters at joins, force a re-mux:

```bash
ffmpeg -y -f concat -safe 0 -i list.txt \
  -c:v libx264 -preset veryfast -crf 23 \
  -c:a aac -b:a 128k -ar 48000 out.mp4
```

## Quick probe

```bash
# Duration in seconds
ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 video.mp4

# Codec and dimensions
ffprobe -v error \
  -select_streams v:0 \
  -show_entries stream=codec_name,width,height,r_frame_rate \
  -of json video.mp4
```

## Sizing hints

| Bitrate | 10 min | 1 hour |
|---|---|---|
| 360 kbit/s (current default) | ~27 MB | ~160 MB |
| 800 kbit/s (higher quality) | ~60 MB | ~360 MB |
| 1500 kbit/s (near-source) | ~110 MB | ~675 MB |

If the source is a screen recording (text-heavy, mostly static), drop
CRF to 28 — the perceived quality is the same and the file is smaller.

## Downloading

```bash
# Direct video URL
curl -L -o input.mp4 "https://example.com/video.mp4"

# YouTube / Vimeo / etc.
uvx yt-dlp -f mp4 -o input.mp4 "<url>"
```

`yt-dlp` is preferred over `youtube-dl` — it's actively maintained.
