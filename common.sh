#!/bin/bash
# Shared encoding/decoding parameters for file2mp4.sh, mp42file.sh, and
# estimate.sh.

# Side length (in pixels) of each square block representing one data bit.
# 16x16 aligns with H.264 luma macroblocks (yuv420p) for lossy resilience.
BLOCK_SIZE=16
# Video dimensions in pixels (4K UHD).
FRAME_WIDTH_MP4=3840
FRAME_HEIGHT_MP4=2160

# Raw data frame dimensions (in data pixels), scaled down by BLOCK_SIZE.
FRAME_WIDTH=$(echo "${FRAME_WIDTH_MP4}/${BLOCK_SIZE}" | bc)
FRAME_HEIGHT=$(echo "${FRAME_HEIGHT_MP4}/${BLOCK_SIZE}" | bc)
# Video frame rate (FPS) for both the raw stream and MP4 video.
MP4_FPS=60

# Raw pixel format (monob = 1 bit/pixel) for encoding/decoding data frames.
PIX_FMT=monob
# Bytes per raw monob frame (1 bit/px = 8 px/byte; used for zero-padding).
NEXT_SIZE=$(echo "($FRAME_WIDTH*$FRAME_HEIGHT)/8" | bc)
