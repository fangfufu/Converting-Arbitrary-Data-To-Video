# Converting-Arbitrary-Data-To-Video
Two shell scripts for converting arbitrary files into video format, and back
again.

**Update:** Please use https://github.com/fangfufu/VHSFS instead. I am
archiving this project. 

## Introduction
This set of shell scripts allows you to convert an arbitrary file into an MP4
video file, and vice versa.

## Requirements
- `bash`
- `ffmpeg`
- `gzip`
- `bc`
- Standard coreutils (`dd`, `stat`)

## How to use
To convert from a file to a video:

```bash
./file2mp4.sh "$FILENAME" "$VIDEONAME.mp4"
```

To convert from a video to a file:

```bash
./mp42file.sh "$VIDEONAME.mp4" "$FILENAME"
```

To estimate the maximum video frame count and duration before encoding:

```bash
./estimate.sh "$FILENAME"
```

Comparing `ffmpeg`'s live `frame=` and `time=` output against the result from
`estimate.sh` helps you gauge your progress while `file2mp4.sh` is running
(compressible files will finish earlier than the upper-bound estimate).

## How it works

### Encoding (`file2mp4.sh`)
1. **Compression:** The input file is compressed with `gzip -1 -c` (keeping
   the original file untouched). Using `gzip` provides fast compression, a
   CRC32 + size integrity check, and an explicit end-of-stream marker.
2. **Frame padding:** One raw frame's worth of zero bytes
   (`NEXT_SIZE = (FRAME_WIDTH × FRAME_HEIGHT) / 8`) is appended via
   `dd if=/dev/zero` so the final frame is complete and not truncated by
   `ffmpeg`. Because `gzip` stops at its end-of-stream marker and ignores
   trailing zero bytes, the padding is dropped cleanly during decoding.
3. **Raw video packing:** The byte stream is interpreted by `ffmpeg` as
   `rawvideo` in `monob` format (1 bit per pixel, 8 pixels per byte) at
   `240×135` (`3840/16 × 2160/16`) and `60` FPS.
4. **Upscaling & encoding:** Each data pixel is scaled up by `BLOCK_SIZE=16`
   using nearest-neighbor scaling (`-sws_flags neighbor`) to `3840×2160` (4K
   UHD) and encoded into intra-only H.264 MP4 (`-pix_fmt yuv420p`,
   `-preset ultrafast`, `-g 1`, `-crf 40`, `-x264-params no-deblock=1:cabac=1`).
   `BLOCK_SIZE=16` aligns each bit with H.264/AVC's standard **16×16 luma
   macroblock**; because `monob` is pure black and white, all data lives in the
   luma (`Y`) plane while chroma (`U`/`V`) stays constant neutral gray, so
   `yuv420p` chroma subsampling does not affect the data and keeps the MP4
   universally compatible with hardware decoders, browsers, and media players.
   Using `-g 1` skips inter-frame motion search since consecutive data frames
   are unrelated, while `cabac=1` and `-crf 40` keep the MP4 compact for flat
   black-and-white 16×16 blocks.

### Decoding (`mp42file.sh`)
1. **Downscaling:** `ffmpeg` reads the input MP4 at `60` FPS, downscales each
   frame by `BLOCK_SIZE=16` using area averaging (`-sws_flags area`), and
   outputs `rawvideo` in `monob` format.
2. **Decompression:** The raw byte stream is piped directly into
   `gzip -d -c` to recover the original file.

## Configuration parameters
All scripts share the following parameters defined in `common.sh`:

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `BLOCK_SIZE` | `16` | Side length (px) of each square data bit block. |
| `FRAME_WIDTH_MP4` | `3840` | Video width in pixels (4K UHD). |
| `FRAME_HEIGHT_MP4` | `2160` | Video height in pixels (4K UHD). |
| `FRAME_WIDTH` | `240` | Width in pixels (`FRAME_WIDTH_MP4 / BLOCK_SIZE`). |
| `FRAME_HEIGHT` | `135` | Height in pixels (`FRAME_HEIGHT_MP4 / BLOCK_SIZE`). |
| `MP4_FPS` | `60` | Frame rate (FPS) for both raw stream and MP4 video. |
| `PIX_FMT` | `monob` | Raw pixel format (1 bit/pixel) for data stream. |

At `3840×2160` with `BLOCK_SIZE=16`, `monob` (1 bit/pixel), and `MP4_FPS=60`,
each frame carries `240 × 135 / 8 = 4,050` bytes (~243 KB/s of
`gzip`-compressed data at 60 FPS).

## Benchmark & file size overhead
Tested on a `1.00 MiB` (`1,048,576` bytes) `/dev/urandom` file (worst-case
incompressible input) with the default 4K `monob` / intra-only H.264 settings:

| Metric | Result |
| :--- | :--- |
| Input size | `1.00 MiB` (`1,048,576` bytes) |
| Output MP4 size | `4.13 MiB` (`4,328,983` bytes, **~4.1×** blow-up) |
| Video duration | `4.32s` (`259` frames at 60 FPS, `~8,018 kb/s`) |
| Encode time (`file2mp4.sh`) | `1.61s` real (~`650 KiB/s`) |
| Decode time (`mp42file.sh`) | `0.83s` real (~`1.20 MiB/s`, `7.23x` realtime) |
| Round-trip verification | Exact byte-for-byte match |

Expect roughly **~4.1× file size expansion** on already-compressed or random
data; compressible files (text, logs, uncompressed binaries) will produce
proportionally smaller and shorter videos thanks to `gzip -1`.

## Examples
- [Debian Netinst image (AMD64)][debian-yt] — encoded from the Debian Netinst
  ISO for the AMD64 architecture, downloaded from
  [cdimage.debian.org][debian-iso].

[debian-yt]: https://www.youtube.com/watch?v=Ea0WJjZW3rk
[debian-iso]: https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/


