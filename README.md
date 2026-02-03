# MP4 Demux Tool

This tool separates multiple video feeds stored inside a single MP4 file
into individual video files using ffmpeg.

## Requirements

- macOS or Linux
- ffmpeg installed

Install ffmpeg on macOS:

```
brew install ffmpeg
```

## How to use

1. Unzip this folder anywhere.
2. Open Terminal in the folder.
3. Run:

```
chmod +x demux_mp4.sh
./demux_mp4.sh /full/path/to/your_video.mp4
```

## Output

A folder named `<video>_demuxed` will be created containing:

- video_video_0.mp4
- video_video_1.mp4
- audio_audio_0.m4a

Save and exit.
