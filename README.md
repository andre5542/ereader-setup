# E-reader setup

With this setup, you read on the Xteink when you are out and on the Kindle at home, and you listen on the phone. [Storyteller](https://storyteller.sh/docs/welcome/), a self-hosted server that lines up ebooks with their audiobooks, keeps your reading position. If you run my fork of that server, highlights, notes, bookmarks, and reading time sync too.

Most parts are open-source projects that I forked and changed slightly. I mostly wanted to reach my server from anywhere without opening a port, so the phone app contains a Tailscale proxy. The e-readers can use the same proxy as a relay over Wi-Fi.

> [!WARNING]
> The Garmin watch is still a test. On a real Forerunner 255S Music, books download over home Wi-Fi and play. Nobody has played a whole book yet, and downloads away from home do not work. See [what works](docs/devices.md#garmin-watch).

<img src="docs/images/same-place.png" width="800" alt="The same page of Alice in Wonderland on Storyteller's website, in the phone app, on the Kindle, and on the X3, all at 45%. The watch shows its list of books." />

In this test, KOReader highlighted a sentence and sent its place to a test server. Each other device then opened the book at the same place by itself. The website and the app show the highlight too. The X3 only lists it with the clippings.

<img src="docs/images/same-library.png" width="800" alt="The same nine books on Storyteller's website, in the phone app, on the Kindle, on the X3, and in the watch's list" />

This is the same library on each of them, with nine test books.

The pictures come from emulators and simulators. The watch is a drawing made from the app's own code.

## Guides

- [Set up from scratch](docs/setup.md)
- [Devices](docs/devices.md): what syncs, the relay, `storyteller.local`, the Kindle, and the Xteink
- [Server](docs/server.md): Storyteller, alignment, and Tailscale
- [Audiobooks with Kokoro](docs/audiobooks.md)
- [Saved articles from Firefox with Readeck](docs/readeck.md)

## Map

Dotted boxes are optional.

```mermaid
flowchart TD
  owned["Audiobook you own"] -- upload --> server
  tts["Kokoro AI narration"] -- upload --> server
  ghost["ghost-story on a faster PC<br/>speech analysis"] -- alignment --> server
  server["Storyteller server :8001<br/>library, alignment, reading position"]
  server <-- "Tailscale, or home network" --> phone["Phone: Storyteller+<br/>read, listen, relay"]
  phone <-- "relay on an allowed Wi-Fi or hotspot" --> readers
  server <-- "home network, once storyteller.local is set up" --> readers
  subgraph readers["E-readers"]
    kindle["Kindle + KOReader"]
    xteink["Xteink + CrossInk"]
  end
  server <-- "/api/watch" --> watch["Garmin watch: WatchShelf<br/>(a test, downloads at home only)"]
  classDef optional stroke-dasharray: 2 4
  class tts,ghost,watch optional
```

## Parts

| Part | Stable | Newest | Fork changes |
|---|---|---|---|
| [Storyteller server](docs/server.md) | None | `ghcr.io/andre5542/storyteller:latest` | [List](https://github.com/andre5542/storyteller/blob/main/docs/fork-changes.md#server-changes) |
| [Storyteller+](https://github.com/andre5542/storyteller), the Android app and relay | [2.12.0-b28](https://github.com/andre5542/storyteller/releases/tag/v2.12.0-b28) | [Nightly](https://github.com/andre5542/storyteller/releases) | [List](https://github.com/andre5542/storyteller/blob/main/docs/fork-changes.md) |
| [CrossInk](https://github.com/andre5542/crossink-storyteller), the Xteink firmware | [2.0.0.52](https://github.com/andre5542/crossink-storyteller/releases/tag/v2.0.0.52) | [Nightly](https://github.com/andre5542/crossink-storyteller/releases) | [List](https://github.com/andre5542/crossink-storyteller/blob/main/docs/fork-changes.md) |
| [Kindle plugin](https://github.com/andre5542/storyteller-koreader-plugin), from [xrishox's plugin](https://github.com/xrishox/Storyteller-Koreader-Plugin) | None | [Latest release](https://github.com/andre5542/storyteller-koreader-plugin/releases/latest) | [List](https://github.com/andre5542/storyteller-koreader-plugin/blob/main/docs/fork-changes.md) |
| [Kindle `.local` patch](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua), which finds the server or the relay | None | `main` | |
| [WatchShelf](https://github.com/andre5542/WatchShelf), the Garmin app. It is a test. | None | [Newest alpha](https://github.com/andre5542/WatchShelf/releases) | [List](https://github.com/andre5542/WatchShelf/blob/main/docs/fork-changes.md) |
| [Kokoro narration](https://github.com/andre5542/storyteller-kokoro) | None | `main` | |
| Readeck plugins for the [Xteink](https://github.com/TranquilMarmot/crosspoint-readeck) and the [Kindle](https://github.com/andre5542/readeck-koplugin) | None | See [the guide](docs/readeck.md) | [Kindle list](https://github.com/andre5542/readeck-koplugin/blob/main/docs/fork-changes.md) |

A Nightly is a new build that is not tested on a device yet. I test it before I make it stable. To test firmware without a device, use [uxjulia's simulator](https://github.com/uxjulia/crossink-simulator), which the CrossInk simulator build downloads.

Do not use the WatchShelf release that GitHub marks as Latest. It is the older 0.1.0, which cannot sign in with a code.

## Versions that work together

Every device talks only to the server, so each device only has to match the server. The table gives the oldest version that works. "Fork" is my server image, with the date of the build.

| Feature | Server | Device |
|---|---|---|
| Reading position | Storyteller 3 beta, or the fork | CrossInk 2.0.0.52, any app or Kindle plugin |
| Link with a code | Storyteller 2.12.0 beta 3 | CrossInk 2.0.0.52, any Kindle plugin |
| Highlights, notes, and bookmarks | Fork, December 17 | App 2.12.0-b39, Kindle plugin 1.2.0, CrossInk Nightly with `Clippings` on |
| Reading time | Fork, December 17 | Kindle plugin 1.2.0, CrossInk Nightly with `Reading Stats` on |
| Covers on the X3 and X4 | Fork | CrossInk 2.0.0.52 |
| Gutenberg browsing and audio versions | Fork | The app |
| Garmin watch, sign-in and the book list | Fork, December 20 | WatchShelf 0.2.0 |
| Garmin watch, downloads on home Wi-Fi | Fork, December 20 | WatchShelf 0.3.4 |
| Garmin watch, download address filled in by the server | Fork, December 31 | WatchShelf 0.3.5 |
| Articles screen for Readeck | A Readeck server | CrossInk 2.1.0.72 |
| Kokoro narration | Any with the `/api/v2` book API | |

The two CrossInk switches are in `Settings > System > Sync Server`.

## What is tested

Every night, a test in emulators passes one reading position between the newest Kindle plugin, CrossInk, app, and web reader. It passed on December 29, 2026. On a real X3, CrossInk 2.0.0.52 was tested, and the Articles screen for Readeck works.

These still need a test or a decision:

- [ ] The rest of CrossInk 2.1.0.60 and later on the X3
- [ ] Kindle plugin 1.3.0 and later on the Kindle, and Readeck there
- [ ] A whole book on the Garmin watch, and downloads away from home
- [ ] The [new server](docs/server.md#new-server), and [where alignment runs](docs/server.md#alignment)
