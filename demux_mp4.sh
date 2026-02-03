#!/usr/bin/env bash
set -e

if [ $# -ne 1 ]; then
  echo "Usage: demux_mp4.sh <input_file.mp4>"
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

VIDEO_COUNT=$(ffprobe -v error \
  -select_streams v \
  -show_entries stream=index \
  -of csv=p=0 "$INPUT" | wc -l)

if [ "$VIDEO_COUNT" -eq 0 ]; then
  echo "No video streams found"
  exit 1
fi

i=0
while [ $i -lt "$VIDEO_COUNT" ]; do
  ffmpeg -y -i "$INPUT" \
    -map 0:v:$i \
    -c copy \
    "$OUTDIR/${NAME}_video_$i.mp4"
  i=$((i + 1))
done

AUDIO_COUNT=$(ffprobe -v error \
  -select_streams a \
  -show_entries stream=index \
  -of csv=p=0 "$INPUT" | wc -l)

j=0
while [ $j -lt "$AUDIO_COUNT" ]; do
  ffmpeg -y -i "$INPUT" \
    -map 0:a:$j \
    -c copy \
    "$OUTDIR/${NAME}_audio_$j.m4a"
  j=$((j + 1))
done

echo "Done. Output in $OUTDIR"
