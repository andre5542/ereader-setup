# Devices

## What syncs

| | Reading position | Highlights, notes and bookmarks | Reading time |
|---|---|---|---|
| Phone (Storyteller+) | With the Storyteller server | With the fork's server, Nightly 2.12.0-b39 or later | Counted by the fork's server from the app's positions |
| Kindle (KOReader) | With the server through the plugin | With the fork's server, plugin 1.2.0 or later | With the fork's server, plugin 1.2.0 or later |
| Xteink (CrossInk) | With the server | With the fork's server, Nightly 2.0.0.56 or later (`Sync Clippings`) | With the fork's server, Nightly 2.0.0.56 or later (`Include Stats`) |
| Garmin watch (WatchShelf) | With the fork's server only, alpha | | |

Which versions go together: [README](../README.md#versions-that-work-together).

## Connections

Every device reaches the server one of two ways:

- **Relay on an allowed Wi-Fi or hotspot.** The phone shares its Tailscale
  connection with the Kindle and Xteink on its hotspot or on a Wi-Fi network
  you allowed. See [Phone relay](#phone-relay).
- **Home network, once `storyteller.local` is set up.** The phone, Kindle and
  Xteink all reach the server directly. See
  [server.md](server.md#publish-storytellerlocal).

## Addresses

| From | Storyteller address |
|---|---|
| Storyteller+ with **Switch automatically** on | `http://storyteller.local:8001` (uses the relay at `127.0.0.1:8001` while connected) |
| E-readers | `http://storyteller.local:8001` |
| OPDS catalog | `http://storyteller.local:8001/opds/v1` |

Use `http://`, not `https://`. With the relay off or disconnected, the app uses
`storyteller.local` directly, so the server must publish that name. Android only
looks up `.local` names over Wi-Fi. The
[fork's README](https://github.com/andre5542/storyteller#readme) is the current
reference for the relay.

## Phone relay

1. In Storyteller+, open **Settings > Tailscale relay**, turn it on and log in.
2. Enter the server's Tailscale IP or MagicDNS name and save.
3. Under **Who can use it**, turn on **Hotspot**. For Wi-Fi, turn on **Wi-Fi
   network**, tap **Allow location access** (choose Precise), join the network
   and tap **Share on "name"**.
4. Under **This phone**, turn on **Switch automatically**. If the app's server
   is saved neither as `storyteller.local` nor as the relay's Tailscale address,
   change it to `http://storyteller.local:8001`.
5. In the Tailscale admin console, turn off key expiry for `storyteller-relay`.

- Only the server and the listed ports are forwarded. The defaults are `8001`
  (Storyteller) and `5758` (KOSync/BookBridge). Remove ports you don't use.
- Reading Wi-Fi names needs Android's location permission.
- Mobile data and VPNs are never shared.

## How `storyteller.local` works (mDNS)

- The relay answers on UDP 5353. This is needed because the hotspot's address
  can change (Android 11 and later pick it at random).
- If another device answers the name on a network, the relay stays quiet there.
  It checks about once a minute and holds off for 150 seconds after the last
  answer.
- Clients can keep the phone's answer for up to 120 seconds (simple resolvers
  get 10), so expect a short failure window after switching networks.
- **At home without the phone,** the server must answer the name itself. See
  [server.md](server.md#publish-storytellerlocal).

## Kindle

Needs a jailbreak and KOReader. Follow
[kindlemodding.org/jailbreaking](https://kindlemodding.org/jailbreaking/) first.

1. Install the [Storyteller plugin](https://github.com/andre5542/storyteller-koreader-plugin)
   (this setup's fork of [xrishox's plugin](https://github.com/xrishox/Storyteller-Koreader-Plugin))
   in `koreader/plugins/` as `storyteller.koplugin`. It can update itself
   from its own menu (**Plugin updates**).
2. Copy [`2-mdns-local.lua`](https://github.com/andre5542/storyteller/blob/main/koreader/2-mdns-local.lua)
   to `koreader/patches/` and restart KOReader. The Kindle can't look up
   `.local` names without it. The patch also adds a firewall rule for the
   replies, which lasts until the Kindle restarts (KOReader adds it again).
3. Set the plugin's server to `http://storyteller.local:8001` and log in.
4. Download books through the plugin. It only syncs books it downloaded.
   To save space, pick the plain EPUB, not the much larger read-aloud.

### If the name doesn't resolve

- Phone relay log, lines starting `mdns:`. They show whether it's answering,
  couldn't start, or replied to the Kindle.
- On the Kindle: `grep mdns-local /mnt/us/koreader/crash.log`.

To read articles saved in Firefox, see [readeck.md](readeck.md#4-kindle).

## Xteink (CrossInk)

Tested on an Xteink X3 (the stable release) and in the simulator; the other
Xteink models have only run in the simulator. Back up the current firmware
before flashing.

1. In the sync settings, choose **Storyteller** as the sync server type.
2. Enter the server address, username and password.
3. In a book, use **Sync Book**.
4. Browse books in **File Transfer > Storyteller**. `Download all` queues every
   book in a list; leaving the screen pauses it.

With the fork's server, Nightly 2.0.0.56 and later can also send clippings
(`Sync Clippings`) and reading time (`Include Stats`); older builds, or
upstream Storyteller, keep them on the device. Whether this firmware resolves
`storyteller.local` on real hardware is unconfirmed. If it doesn't, use the
phone's current IP address. The Nightly self-test (2.1.0.61 and later,
`Settings > System > Advanced > Self-test`) checks both addresses.

To read articles saved in Firefox, see [readeck.md](readeck.md).
