# Devices

## What syncs

| | Reading position | Highlights, notes, and bookmarks | Reading time |
|---|---|---|---|
| Phone (Storyteller+) | Yes | With the fork's server | Counted by the fork's server |
| Kindle (KOReader) | Yes | With the fork's server | With the fork's server |
| Xteink (CrossInk) | Yes | With the fork's server, no notes | With the fork's server |
| Garmin watch (WatchShelf) | [A test, at home](#garmin-watch) | No | No |

The README lists the [versions that work together](../README.md#versions-that-work-together).

## One address

All devices use `http://storyteller.local:8001`, with `http` and not `https`. Two things can answer to that name:

- Away from home, the phone. Storyteller+ contains a relay that shares its Tailscale connection on the phone's hotspot, or on a Wi-Fi network that you allow.
- At home, the server, after you [publish the name](server.md#publish-storytellerlocal). If something else on the network already answers to the name, the phone stays quiet.

If you change networks, a device can keep the old answer for up to two minutes.

The library is also an OPDS catalog at `http://storyteller.local:8001/opds/v1`.

## Phone relay

<img src="images/storyteller-app.png" height="400" alt="Storyteller+ on the phone: the books that you are reading, that you can start, and that you added recently" />

_Storyteller+ in an Android emulator, with test books._

The [Storyteller+ README](https://github.com/andre5542/storyteller#set-up-the-phone) has the steps. The relay only forwards the ports that you list. The defaults are `8001` for Storyteller and `5758` for KOSync or BookBridge, so remove the one that you do not use.

## Kindle

<img src="images/kindle-library.png" height="400" alt="The plugin's library, with nine covers and the progress of each book" /> <img src="images/kindle-reading.png" height="400" alt="A page of Moby-Dick with two highlights" />

_KOReader on a computer, with test books._

You need a jailbroken Kindle with KOReader.

1. Download `storyteller.koplugin-<version>.zip` from the [plugin's releases](https://github.com/andre5542/storyteller-koreader-plugin/releases/latest), and unzip it in `koreader/plugins/`. Later, it updates itself with `Storyteller > Plugin updates`.
2. Copy [`2-mdns-local.lua`](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua) to `koreader/patches/`. Without this patch, the Kindle cannot find `.local` names.
3. Restart KOReader.
4. In `Tools > Storyteller`, set the server to `http://storyteller.local:8001`. Then choose `Link device`, and enter the code on the page that it shows.
5. Download your books with the plugin, because it only syncs the books that it downloaded. To save space, choose the standard EPUB and not the read-aloud.

If the Kindle cannot find the server, run `Storyteller > Test connection`. It says which step fails and what to try. For more detail, look for `mdns-local` in `koreader/crash.log`, or for `mdns:` in the relay log on the phone.

## Xteink

<img src="images/x3-library.png" height="400" alt="The Storyteller menu: search, currently reading, all books, collections, series, and authors" /> <img src="images/x3-sync.png" height="400" alt="The sync question, with the place of the phone and the place of the reader" /> <img src="images/x3-articles.png" height="400" alt="The Articles screen, with Sync, Download articles, and two articles" />

_The X3 simulator, with test books: the Storyteller library, the question when two devices are at different places, and the articles._

CrossInk 2.0.0.52, the stable release, is tested on an X3. The other models only ran in the simulator.

1. Back up the current firmware, then [install CrossInk](https://github.com/andre5542/crossink-storyteller/blob/main/docs/installation.md#installing-this-storyteller-fork).
2. In `Settings > System > Sync Server`, set `Server Type` to `Storyteller` and enter the server's address.
3. Choose `Link with code`, and approve the code on your phone.
4. Download your books in `File Transfer > Storyteller`.

`Auto Sync` in the same settings syncs a book when you open or close it. [CrossInk's Storyteller page](https://github.com/andre5542/crossink-storyteller/blob/main/docs/storyteller.md) has the rest.

I do not know yet if a real X3 can find `storyteller.local`. If it cannot, use the IP address of the phone or the server. In Nightly 2.1.0.61 and later, `Settings > System > Advanced > Self-test` tries the name.

## Garmin watch

> [!WARNING]
> This is still a test, on one watch: a Forerunner 255S Music.

<img src="images/watch-sign-in.png" height="200" alt="The watch shows an address and a code to approve on the phone" />

_A drawing made from the app's own code, not a photo._

The app is [WatchShelf](https://github.com/andre5542/WatchShelf). To try it, follow its [install steps](https://github.com/andre5542/WatchShelf/blob/main/docs/storyteller-install.md#without-an-https-address-a-test).

What works on that watch:

- Sign-in and the book list, through the phone's relay
- Downloads over home Wi-Fi, from the IP address of the server
- Playback, and your place goes back to the server

What does not work, or is not tested:

- A name such as `storyteller.local` as the download address. Use the IP address.
- Downloads away from home
- A whole book from start to end
- The Forerunner 255 Music

In Docker, the server does not know its own address. To let it fill in the address on the watch, set `WATCH_HOME_URL` in [`compose.yaml`](../server/compose.yaml), then sign in again on the watch. This part is new and not tested on a real watch yet.

## Saved articles

To read articles that you saved in Firefox on the Xteink or the Kindle, see [Saved articles with Readeck](readeck.md).
