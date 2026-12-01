# E-reader setup

Read on the Xteink when out, on the Kindle at home, and listen anywhere.
Storyteller keeps the reading position. Highlights and notes don't sync yet.

> **Draft.** Compiled from planning notes, the `andre5542` forks and project
> docs. The setup commands haven't been run as written. Check
> [what to confirm](#to-confirm) first.

## Map

Solid lines work with stock software or the forks. Broken lines still need
testing, setup or building, as labelled. Dotted boxes are optional extras.

```mermaid
flowchart TD
  owned["Audiobook you own"] -- upload --> server
  tts["Kokoro AI narration<br/>(run by hand)"] -. upload .-> server
  server["Storyteller server :8001<br/>library, alignment, reading position"]
  whisper["whisper.cpp<br/>transcription (optional, separate server)"] -. used for alignment .-> server
  server <-- "Tailscale" --> phone["Phone: Storyteller+<br/>read, listen, relay"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> kindle["Kindle + KOReader"]
  server <-. "home network, once storyteller.local is set up" .-> kindle
  phone <-. "relay on hotspot (needs testing)" .-> xteink["Xteink + CrossInk branch"]
  classDef optional stroke-dasharray: 2 4
  class tts,whisper optional
```

```mermaid
flowchart LR
  phone["Phone highlights"] -. "needs app work" .-> store["Shared notes store<br/>(to choose)"]
  kindle["Kindle highlights"] -. "upload only in the CrossPoint Sync plugin" .-> store
  xteink["Xteink clippings"] -. "to test" .-> store
```

## Use cases

| Use case | How it works | Still open |
|---|---|---|
| Xteink on the go | Phone hotspot and relay; CrossInk syncs with Storyteller | Test on real hardware |
| Kindle at home | KOReader reaches the server directly or through the phone | Record the plugin version in use |
| Audiobooks anywhere | Own audiobook or Kokoro, aligned by Storyteller, played on the phone | One-step AI audiobook |
| Read-later articles | Readeck or Wallabag | Choose one and set it up |
| Large libraries on the phone | Storyteller+ **Library** screen (home > All books) | Check with a real library |

## Components

| Component | Where it lives |
|---|---|
| Storyteller+ phone app and relay | [andre5542/storyteller](https://github.com/andre5542/storyteller) |
| Storyteller server | [docs/server.md](docs/server.md). Record the image tag you run. |
| Kindle `.local` patch | [`koreader/2-mdns-local.lua`](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua) |
| Kindle sync plugin | [xrishox/Storyteller-Koreader-Plugin](https://github.com/xrishox/Storyteller-Koreader-Plugin) (the one the relay README uses) |
| Xteink firmware | [andre5542/CrossInk](https://github.com/andre5542/CrossInk), branch `feat/storyteller-sync` (not merged) |
| Firmware testing | [andre5542/crosspoint-simulator](https://github.com/andre5542/crosspoint-simulator) |

## Docs

- [Devices: relay, `storyteller.local`, Kindle, Xteink](docs/devices.md)
- [Server: Storyteller, Tailscale, whisper.cpp](docs/server.md)
- [Audiobooks with Kokoro](docs/audiobooks.md)
- [What syncs](docs/sync.md)

## To confirm

- [ ] New server setup. See [server.md](docs/server.md#new-server).
- [ ] Storyteller image tag and transcription settings.
- [ ] E-reader firmware versions.
- [ ] Which Kindle sync plugin is installed.
