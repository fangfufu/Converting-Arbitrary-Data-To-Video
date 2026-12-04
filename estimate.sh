#!/bin/bash
# Usage: ./estimate.sh <input_file>

# Must match the encoding parameters in file2mp4.sh.
BLOCK_SIZE=16
FRAME_WIDTH_MP4=3840
FRAME_HEIGHT_MP4=2160
FRAME_WIDTH=$(echo "${FRAME_WIDTH_MP4}/${BLOCK_SIZE}" | bc)
FRAME_HEIGHT=$(echo "${FRAME_HEIGHT_MP4}/${BLOCK_SIZE}" | bc)
MP4_FPS=60

# Input file size in bytes and data capacity per frame/second (monob = 1 bpp).
FILE_SIZE=$(stat -c%s "$1")
NEXT_SIZE=$(echo "($FRAME_WIDTH*$FRAME_HEIGHT)/8" | bc)
BYTES_PER_SEC=$((NEXT_SIZE * MP4_FPS))

# Upper-bound frame count and duration (compressible files will be shorter).
EST_FRAMES=$((FILE_SIZE / NEXT_SIZE + 1))
EST_SECS=$(echo "scale=2; $EST_FRAMES / $MP4_FPS" | bc)

echo "Input size: $FILE_SIZE bytes"
echo "Estimated max frames: $EST_FRAMES"
echo "Estimated max duration: ${EST_SECS}s (at ${MP4_FPS} FPS)"
