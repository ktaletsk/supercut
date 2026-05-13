#!/usr/bin/env bash
# cut.sh — re-encode and concatenate timestamped segments of a video.
#
# Usage:
#   cut.sh <input-video> <output-video> <segment> [<segment> ...]
#
# Where <segment> is "START-END" with timestamps as either:
#   - HH:MM:SS  (e.g. 00:02:03)
#   - MM:SS     (e.g. 27:58)
#   - seconds   (e.g. 1678)
#
# Example:
#   cut.sh in.mp4 out.mp4 "02:03-04:03" "00:27:58-00:29:25" "4425-4468"
#
# All segments are re-encoded to a normalized format (1280-wide, H.264
# veryfast CRF 23, AAC 128k, 48 kHz) before concatenation so the joins
# are clean and the output is broadly compatible.

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 <input-video> <output-video> <START-END> [<START-END> ...]" >&2
  exit 1
fi

IN="$1"; shift
OUT="$1"; shift

if [[ ! -f "$IN" ]]; then
  echo "error: input not found: $IN" >&2
  exit 1
fi

# Resolve a timestamp string to seconds (float).
to_seconds() {
  local ts="$1"
  python3 -c "
import sys
ts = sys.argv[1].strip()
parts = ts.split(':')
if len(parts) == 1:
    print(float(parts[0]))
elif len(parts) == 2:
    m, s = parts
    print(int(m) * 60 + float(s))
elif len(parts) == 3:
    h, m, s = parts
    print(int(h) * 3600 + int(m) * 60 + float(s))
else:
    sys.exit('bad timestamp: ' + ts)
" "$ts"
}

TMP="$(mktemp -d -t supercut.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT
LIST="$TMP/list.txt"
: > "$LIST"

i=0
total=0
for seg in "$@"; do
  if [[ "$seg" != *-* ]]; then
    echo "error: segment must be START-END, got: $seg" >&2
    exit 1
  fi
  start_ts="${seg%-*}"
  end_ts="${seg#*-}"
  start=$(to_seconds "$start_ts")
  end=$(to_seconds "$end_ts")
  dur=$(python3 -c "print(${end} - ${start})")
  if python3 -c "import sys; sys.exit(0 if ${dur} > 0 else 1)"; then
    :
  else
    echo "error: end must be after start (got start=${start} end=${end})" >&2
    exit 1
  fi
  total=$(python3 -c "print(${total} + ${dur})")
  out="$TMP/seg_$(printf '%02d' "$i").mp4"
  echo ">>> [$i] ${start_ts} -> ${end_ts}  (${dur}s)" >&2
  ffmpeg -y -hide_banner -loglevel error \
    -ss "$start" -i "$IN" -t "$dur" \
    -vf "scale=1280:-2" \
    -c:v libx264 -preset veryfast -crf 23 \
    -c:a aac -b:a 128k -ar 48000 \
    -movflags +faststart \
    "$out"
  echo "file '$out'" >> "$LIST"
  i=$((i + 1))
done

echo ">>> concatenating ${i} segment(s) (${total}s total)..." >&2
ffmpeg -y -hide_banner -loglevel error \
  -f concat -safe 0 -i "$LIST" -c copy "$OUT"

dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")
size=$(ls -l "$OUT" | awk '{print $5}')
echo ">>> wrote $OUT (${dur}s, ${size} bytes)" >&2
