# E-reader setup

Read on the Xteink when out, on the Kindle at home, and listen anywhere, on
the phone or a Garmin watch. Storyteller keeps the reading position. With the
fork's server, highlights, notes, bookmarks and reading time sync too (see
[Versions that work together](#versions-that-work-together)).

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
  ghost["ghost-story on a faster PC<br/>speech analysis (optional)"] -- used for alignment --> server
  server <-- "Tailscale" --> phone["Phone: Storyteller+<br/>read, listen, relay"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> kindle["Kindle + KOReader"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> xteink["Xteink + CrossInk"]
  server <-- "home network, once storyteller.local is set up" --> phone
  server <-- "home network, once storyteller.local is set up" --> kindle
  server <-- "home network, once storyteller.local is set up" --> xteink
  server <-- "/api/watch" --> watch["Garmin watch: WatchShelf<br/>(optional, alpha)"]
  classDef optional stroke-dasharray: 2 4
  class tts,ghost,watch optional
```

## Components

| Component | Where it lives |
|---|---|
| Storyteller+ phone app and relay | [andre5542/storyteller](https://github.com/andre5542/storyteller) |
| Storyteller server | [docs/server.md](docs/server.md), the fork's image `ghcr.io/andre5542/storyteller` built from `main` |
| Kindle `.local` patch | [`koreader/2-mdns-local.lua`](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua). Uses mDNS to resolve `storyteller.local` to the server or the phone's relay, whichever is available |
| Kindle sync plugin | [andre5542/storyteller-koreader-plugin](https://github.com/andre5542/storyteller-koreader-plugin), a fork of [xrishox's plugin](https://github.com/xrishox/Storyteller-Koreader-Plugin) |
| Xteink firmware | [andre5542/crossInk-storyteller](https://github.com/andre5542/crossInk-storyteller) |
| Garmin watch app | [andre5542/WatchShelf](https://github.com/andre5542/WatchShelf) (store name StoryShelf alpha), optional |
| Kokoro narration script | [andre5542/storyteller-kokoro](https://github.com/andre5542/storyteller-kokoro), optional |
| Saved articles from Firefox | [Readeck](https://readeck.org/) with the [crosspoint-readeck plugin](https://github.com/TranquilMarmot/crosspoint-readeck) on the Xteink and [andre5542/readeck-koplugin](https://github.com/andre5542/readeck-koplugin) on the Kindle, optional. See [docs/readeck.md](docs/readeck.md) |
| Firmware testing | [andre5542/crosspoint-simulator](https://github.com/andre5542/crosspoint-simulator) |

What each fork adds over its original: [Storyteller](https://github.com/andre5542/storyteller/blob/main/docs/fork-changes.md),
[CrossInk](https://github.com/andre5542/crossInk-storyteller/blob/main/docs/fork-changes.md),
[Kindle plugin](https://github.com/andre5542/storyteller-koreader-plugin/blob/main/docs/fork-changes.md),
[Readeck Kindle plugin](https://github.com/andre5542/readeck-koplugin/blob/main/docs/fork-changes.md),
[WatchShelf](https://github.com/andre5542/WatchShelf/blob/main/docs/fork-changes.md).

## Versions that work together

Checked on December 22, 2026. Every device talks to the server, not to the
others, so what has to match is each device and the server.

| Component | Stable | Newest build (not yet tested on a device) | Server it needs |
|---|---|---|---|
| Storyteller server | No numbered releases: run the fork's image, `ghcr.io/andre5542/storyteller:latest` | Same image, rebuilt on each merge to `main` | |
| Storyteller+ app (Android) | [2.12.0-b28](https://github.com/andre5542/storyteller/releases/tag/v2.12.0-b28) (Dec 9) | Nightly [2.13.1-b46](https://github.com/andre5542/storyteller/releases/tag/v2.13.1-b46) (Dec 22) | Storyteller 3 beta or the fork. Gutenberg browsing and audio versions need the fork |
| CrossInk on the Xteink | [2.0.0.52](https://github.com/andre5542/crossInk-storyteller/releases/tag/v2.0.0.52) (Dec 14) | Nightly [2.1.0.65](https://github.com/andre5542/crossInk-storyteller/releases/tag/v2.1.0.65) (Dec 22) | Storyteller 3 beta or the fork. Covers on the X3 and X4 need the fork |
| Kindle plugin | No stable channel: each merge is a release. Newest is [1.3.1](https://github.com/andre5542/storyteller-koreader-plugin/releases/tag/v1.3.1) (Dec 22) | 1.3.1 | Storyteller 3 beta or the fork |
| WatchShelf (StoryShelf alpha) | None yet | [watch-v0.3.1](https://github.com/andre5542/WatchShelf/releases/tag/watch-v0.3.1) (Dec 22), simulator only | The fork's server image from Dec 20 or later (`/api/watch`) |
| Kokoro narration | No releases: `main` (Dec 3) | | Any Storyteller with the `/api/v2` book API |

"Stable" is the release marked Latest. In the Storyteller and CrossInk repos a
Nightly becomes stable only once it has been tested and promoted. Open pull
requests are not in any release.

Some features need a recent enough version on both ends:

| Feature | Server | Storyteller+ app | Kindle plugin | CrossInk |
|---|---|---|---|---|
| Reading position | Storyteller 3 beta or the fork | Any | Any | 2.0.0.52 or later |
| Link a device with a code | Storyteller 2.12.0 beta 3 or later | | Any | 2.0.0.52 or later |
| Highlights, notes and bookmarks | The fork's image from Dec 17 or later | Nightly 2.12.0-b39 or later | 1.2.0 or later | Nightly 2.0.0.56 or later (`Sync Clippings`) |
| Reading time on the server's Stats page | The fork's image from Dec 17 or later | | 1.2.0 or later | Nightly 2.0.0.56 or later (`Include Stats`) |
| Covers on the X3 and X4 | The fork | | | 2.0.0.52 or later |
| Garmin watch, sign-in with a code | The fork's image from Dec 20 or later | | | |

The watch app needs WatchShelf 0.2.0 or later for the code sign-in. A blank
cell means the feature doesn't apply to that component.

**Last combination tested together** (December 22, in CI only: simulators and
KOReader's Linux build, no real device): the server and app from Storyteller's
`main` as merged on December 22, CrossInk 2.1.0.59, the Kindle plugin 1.3.0 and
KOReader's latest release. The watch API was checked the same day by replaying
the watch app's requests, not on a watch.

**Still to confirm on real devices:** CrossInk 2.1.0.60 and later on the X3,
the Kindle plugin 1.3.0 and later on the Kindle, and WatchShelf on a watch.

## Docs

- [Set up from scratch](docs/setup.md)
- [Devices: what syncs, relay, `storyteller.local`, Kindle, Xteink](docs/devices.md)
- [Server: Storyteller, alignment, Tailscale](docs/server.md)
- [Audiobooks with Kokoro](docs/audiobooks.md)
- [Saved articles from Firefox with Readeck](docs/readeck.md), not yet tried on a real device

## To confirm

- [ ] New server setup. See [server.md](docs/server.md#new-server).
- [ ] Storyteller alignment settings: on the server or on another PC. See
      [server.md](docs/server.md#alignment).
- [ ] The Kindle plugin version installed on the Kindle.
- [ ] Readeck on the real server, X3 and Kindle. See
      [readeck.md](docs/readeck.md#what-was-tested).
