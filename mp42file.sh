#!/bin/bash
# Usage: ./mp42file.sh <input_video.mp4> <output_file>

# Side length (in pixels) of each square block representing one data byte.
BLOCK_SIZE=16
# Input video dimensions in pixels.
FRAME_WIDTH_MP4=3840
FRAME_HEIGHT_MP4=2160
# Raw data frame dimensions (in data pixels / bytes), scaled down by BLOCK_SIZE.
FRAME_WIDTH=$(echo "${FRAME_WIDTH_MP4}/${BLOCK_SIZE}" | bc)
FRAME_HEIGHT=$(echo "${FRAME_HEIGHT_MP4}/${BLOCK_SIZE}" | bc)
# Video frame rate (FPS) for both the input MP4 and output raw stream.
MP4_FPS=60
# Raw pixel format (monob = 1 bit/pixel) for decoding frames back to bytes.
PIX_FMT=monob

ffmpeg -y \
    -i "$1" \
    -r "${MP4_FPS}" \
    -f rawvideo \
    -pix_fmt "$PIX_FMT" \
    -vf "scale=iw/${BLOCK_SIZE}:ih/${BLOCK_SIZE}" \
    -video_size "${FRAME_WIDTH}x${FRAME_HEIGHT}" \
    -sws_flags area \
    -r "${MP4_FPS}" \
    pipe:1 | gzip -d -c > "$2"
