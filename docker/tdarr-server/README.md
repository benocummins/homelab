# Tdarr

Shrinks the media library by re-encoding non-HEVC video to HEVC on GPU.

| Stack | Host | Hardware | Notes |
|---|---|---|---|
| `tdarr-server` | host02 | none | Web UI on 8265, nodes connect on 8266 |
| `tdarr-node-nvenc` | host01 | GTX 1050 Ti (NVENC) | Media on local disk, priority 0 |
| `tdarr-node-qsv` | host02 | Intel HD 630 (QSV / VAAPI) | Media over NFS, priority 1. The 940MX has no NVENC. |

Every container sees the library at `/media` and the transcode cache at `/temp`, so no
path translators are needed.

## Flow: `flows/hevc-shrink-gpu.json`

1. Skip files that are already HEVC.
2. Skip files under 4 Mbps overall. They are already small (often already re-encoded), so another
   pass saves little and costs quality. Sonarr/Radarr prefer x265 on grab, so most new files skip Tdarr entirely.
3. Pick the encoder for the node running the job: NVENC if the node has it, else QSV, else the
   job fails. It never falls back to CPU (libx265). Quality is constant QP 26 (NVENC) /
   `global_quality 26` (QSV), preset `slow`. Decoding also runs on the GPU (`hardwareDecoding`), which takes the H.264
   decode load off the CPU and speeds up QSV jobs. Tdarr adds `-hwaccel cuda` (NVENC) or
   `-hwaccel qsv -hwaccel_output_format qsv` (QSV) without forcing it, so FFmpeg falls back to software decode for inputs the GPU cannot decode
   (for example 10-bit H.264, or Xvid on QSV). If a job still fails, the safety checks below keep the original.
4. Copy audio and subtitles untouched, drop data streams, write MKV.
   No audio streams are added, which was the duplicate DD+ 5.1 problem in the old flows.
   Streams MKV can't hold (MP4 `mov_text` subtitles) make the job fail instead of being
   silently dropped, so the original is kept.
5. Safety checks before anything is replaced:
   - Duration must be within 99-101% of the original, otherwise the job fails and the original stays.
   - Size must be 15-92% of the original. Under 15% fails as suspicious, over 92% keeps the original.

CPU transcode workers are set to 0 on both nodes, and the flow itself refuses CPU encoding
(libx265 is far too slow on this hardware).

To tune size vs quality, edit both `HEVC on NVENC` and `HEVC on QSV` plugins in the UI: higher quality number = smaller file.
26 is a sensible start for 1080p TV on 1080p screens. Try 24 for movies you care about.

## Authentication

Auth is always on. Set these in Dockhand (never in Git):

- `tdarr-server`: `TDARR_API_KEY` (starts with `tapi_`, 14+ characters, letters/digits/underscores) and `TDARR_ADMIN_PASSWORD`.
- `tdarr-node-nvenc` and `tdarr-node-qsv`: the same `TDARR_API_KEY`.

On first start the server creates the `admin` user with that password and registers the API key.
Each stack refuses to deploy if its values are missing. Generate a key with
`echo "tapi_$(openssl rand -hex 16)"`.

Nodes talk to the server over plain HTTP on port 8266, so the API key crosses the servers
VLAN unencrypted. Only the two node IPs should be able to reach 8266 on the server.

## First-time setup

1. **Import the flow.** Flows > Import > paste the contents of `flows/hevc-shrink-gpu.json`.
2. **Retire the old flows.** Remove `H265-NVENC-Movies` and `H265-NVENC-TV` from every library.
3. **Library (TV).** Libraries > add or edit:
   - Source: `/media/data/media/tv`
   - Transcode cache: `/temp`
   - Flows tab: select `HEVC shrink (GPU, auto NVENC/QSV)` and turn flows on (classic plugins off).
   - Options: folder watching on, sort queue by size (largest first).
4. **Test on one show first.** Point a second library at a single season folder
   (for example `/media/data/media/tv/Supernatural/Season 01`), let it finish a few episodes,
   and play one on the stereo Roku and one on the 4K TV before turning on the full library.
5. **Movies.** Repeat step 3 with `/media/data/media/movies` once TV looks good.
