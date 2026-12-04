#!/bin/bash
# Usage: ./mp42file.sh <input_video.mp4> <output_file>

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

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
