#!/bin/bash
# Usage: ./file2mp4.sh <input_file> <output_video.mp4>

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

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
    -preset ultrafast \
    -g 1 \
    -crf 40 \
    -x264-params no-deblock=1:cabac=1 \
    "$2"
