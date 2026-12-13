# SeiterTV: the NAS-only tvOS build

A private build of StremioX (GPL-3.0) for one Apple TV. It has **no streaming server of its own**; every
remote video goes through the Stremio server on the NAS, which runs behind the VPN (gluetun/NordVPN). The
Apple TV therefore never fetches video bytes from the internet itself.

## What differs from the Lite build

| | |
| --- | --- |
| Target / scheme | `SeiterTV` in `app/project-nas.yml` (bundle id `dk.seiter.seitertv`, name "SeiterTV") |
| Compile flags | `STREMIOX_NO_EMBEDDED_SERVER` (as Lite) and `STREMIOX_NAS_ONLY` |
| Default server | `StremioServer.nasDefaultBase` = `http://192.168.1.19:8470` (changeable under Settings, Streaming Server) |
| Torrents | enabled; they run on the NAS server |
| Routing | `StremioServer.nasRoute(for:headers:)`, applied in `MPVMetalViewController.loadFile`, the only place a video URL reaches libmpv |
| Fail closed | a remote URL that cannot be sent through the NAS is refused; there is never a direct fallback |
| Pre-fetch | the next-episode prefix download from the Apple TV is switched off |

Local files, LAN/private addresses and the NAS itself are played as they are.

## What is still direct

Only video goes through the NAS. Add-on, catalogue, metadata, image and subtitle requests, the account
sync and YouTube trailers still come from the Apple TV. Handing a stream to an external player (Infuse and
so on) also bypasses the NAS.

## Build

`.github/workflows/build-seitertv.yml` builds the unsigned IPA on a macOS runner (on every push to
`nas-only`, or by hand) and publishes it as the release asset

    https://github.com/ErikSeiter/vortx-nas/releases/download/seitertv-latest/SeiterTV.ipa

Add that link in Resigner ("Add App", paste the link, "Get").
