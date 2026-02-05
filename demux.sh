#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: demux_mp4_onepass.sh <input_file.mp4>"
  exit 1
fi

INPUT="$1"
if [ ! -f "$INPUT" ]; then
  echo "File not found: $INPUT"
  exit 1
fi

BASENAME="$(basename "$INPUT")"
NAME="${BASENAME%.*}"
OUTDIR="${NAME}_demuxed"
mkdir -p "$OUTDIR"

VIDEO_COUNT=$(ffprobe -v error -select_streams v -show_entries stream=index -of csv=p=0 "$INPUT" | wc -l | tr -d ' ')
AUDIO_COUNT=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$INPUT" | wc -l | tr -d ' ')

if [ "$VIDEO_COUNT" -eq 0 ]; then
  echo "No video streams found"
  exit 1
fi

# Target duration (seconds) to force audio length to match
TARGET_DUR=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$INPUT")
if [ -z "${TARGET_DUR:-}" ]; then
  echo "Failed to read duration from input"
  exit 1
fi

# Build a single ffmpeg command that outputs every stream in one run
args=(-y -i "$INPUT")

# Video outputs (copy)
for ((i=0; i<VIDEO_COUNT; i++)); do
  args+=(-map "0:v:$i" -c:v:$i copy "$OUTDIR/${NAME}_video_$i.mp4")
done

# Audio outputs (pad + clamp to target duration to avoid ending early)
for ((j=0; j<AUDIO_COUNT; j++)); do
  args+=(
    -map "0:a:$j"
    -c:a:$j aac -b:a:$j 192k
    -af:a:$j "apad"
    -t "$TARGET_DUR"
    "$OUTDIR/${NAME}_audio_$j.m4a"
  )
done

ffmpeg "${args[@]}"

echo "Done. Output in $OUTDIR"
