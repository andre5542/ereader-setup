# E-reader setup

Read on the Xteink when out, on the Kindle at home, and listen anywhere.
Storyteller keeps the reading position. Highlights and notes don't sync yet.

Assembled mostly from open-source forks with slight changes. I mostly wanted
a way to reach my self-hosted Storyteller server from anywhere without opening
a port. A Tailscale proxy added to the app handles that, and the same relay
works for the e-readers over Wi-Fi.

## Map

Dotted boxes are optional extras.

```mermaid
flowchart TD
  owned["Audiobook you own"] -- upload --> server
  tts["Kokoro AI narration"] -- upload --> server
  server["Storyteller server :8001<br/>library, alignment, reading position"]
  whisper["whisper.cpp<br/>transcription (optional, separate server)"] -- used for alignment --> server
  server <-- "Tailscale" --> phone["Phone: Storyteller+<br/>read, listen, relay"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> kindle["Kindle + KOReader"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> xteink["Xteink + CrossInk"]
  server <-- "home network, once storyteller.local is set up" --> phone
  server <-- "home network, once storyteller.local is set up" --> kindle
  server <-- "home network, once storyteller.local is set up" --> xteink
  classDef optional stroke-dasharray: 2 4
  class tts,whisper optional
```

## Components

| Component | Where it lives |
|---|---|
| Storyteller+ phone app and relay | [andre5542/storyteller](https://github.com/andre5542/storyteller) |
| Storyteller server | [docs/server.md](docs/server.md), built from the fork's `main` |
| Kindle `.local` patch | [`koreader/2-mdns-local.lua`](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua). Uses mDNS to resolve `storyteller.local` to the server or the phone's relay, whichever is available |
| Kindle sync plugin | [xrishox/Storyteller-Koreader-Plugin](https://github.com/xrishox/Storyteller-Koreader-Plugin) (the one the relay README uses), v1.1.2 |
| Xteink firmware | [andre5542/crossInk-storyteller](https://github.com/andre5542/crossInk-storyteller), `main` |
| Kokoro narration script | [andre5542/storyteller-kokoro](https://github.com/andre5542/storyteller-kokoro) |
| Firmware testing | [andre5542/crosspoint-simulator](https://github.com/andre5542/crosspoint-simulator) |

## Docs

- [Set up from scratch](docs/setup.md)
- [Devices: what syncs, relay, `storyteller.local`, Kindle, Xteink](docs/devices.md)
- [Server: Storyteller, Tailscale, whisper.cpp](docs/server.md)
- [Audiobooks with Kokoro](docs/audiobooks.md)

## To confirm

- [ ] New server setup. See [server.md](docs/server.md#new-server).
- [ ] Storyteller transcription settings.
- [ ] E-reader firmware versions.
