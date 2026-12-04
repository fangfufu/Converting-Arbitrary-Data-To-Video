#!/bin/bash
# Usage: ./estimate.sh <input_file>

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

# Input file size in bytes.
FILE_SIZE=$(stat -c%s "$1")

# Upper-bound frame count and duration (compressible files will be shorter).
EST_FRAMES=$((FILE_SIZE / NEXT_SIZE + 1))
EST_SECS=$(echo "scale=2; $EST_FRAMES / $MP4_FPS" | bc)

echo "Input size: $FILE_SIZE bytes"
echo "Estimated max frames: $EST_FRAMES"
echo "Estimated max duration: ${EST_SECS}s (at ${MP4_FPS} FPS)"
