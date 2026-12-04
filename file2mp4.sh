#!/bin/bash
# Usage: ./file2mp4.sh <input_file> <output_video.mp4>

# Side length (in pixels) of each square block representing one data byte.
# 16x16 aligns with H.264 luma macroblocks (yuv420p) for lossy resilience.
BLOCK_SIZE=16
# Output video dimensions in pixels.
FRAME_WIDTH_MP4=3840
FRAME_HEIGHT_MP4=2160

# Raw data frame dimensions (in data pixels / bytes), scaled down by BLOCK_SIZE.
FRAME_WIDTH=$(echo "${FRAME_WIDTH_MP4}/${BLOCK_SIZE}" | bc)
FRAME_HEIGHT=$(echo "${FRAME_HEIGHT_MP4}/${BLOCK_SIZE}" | bc)
# Video frame rate (FPS) for both the raw stream and output MP4.
MP4_FPS=60

# Input file size in bytes.
FILE_SIZE=$(stat -c%s "$1")
# Bytes per raw monob frame (1 bit/px = 8 px/byte; used for zero-padding).
NEXT_SIZE=$(echo "($FRAME_WIDTH*$FRAME_HEIGHT)/8" | bc)
# Raw pixel format (monob = 1 bit/pixel) for encoding data into frames.
PIX_FMT=monob

{
    gzip -1 -c "$1"
    dd if=/dev/zero bs="$NEXT_SIZE" count=1
} | ffmpeg -y \
    -f rawvideo \
    -pix_fmt "$PIX_FMT" \
    -video_size "${FRAME_WIDTH}x${FRAME_HEIGHT}" \
    -r "${MP4_FPS}" \
    -i "pipe:0" \
    -vf "scale=iw*${BLOCK_SIZE}:ih*${BLOCK_SIZE}" \
    -sws_flags neighbor \
    -r "${MP4_FPS}" \
    -pix_fmt yuv420p \
    -preset superfast \
    -x264-params no-deblock=1 \
    "$2"
