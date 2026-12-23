# Saved articles with Readeck

Save an article in Firefox, read it on the Xteink without Wi-Fi.
[Readeck](https://readeck.org/) keeps the articles on the server, and a plugin
in CrossInk downloads them. No other firmware and no reboot into one.

These steps are for home Wi-Fi. Reaching Readeck away from home through the
phone relay isn't set up: the relay doesn't forward port 8000 by default, and
this hasn't been tried.

**Not yet tried on a real server or a real X3.** See
[what was tested](#what-was-tested).

## 1. Server

Docker must already run, see [server.md](server.md#storyteller). From the
`server/readeck/` folder, with [this compose file](../server/readeck/compose.yaml):

```bash
docker compose up -d
docker compose logs     # look for errors
```

1. Open `http://<server's LAN IP>:8000`. The first page asks you to create a
   user, who becomes the admin. Do it right away: until then, anyone on the
   network can.
2. If you run a firewall, allow TCP 8000 from the LAN.
3. Give the server a DHCP reservation if it doesn't have one. The X3 and
   Firefox both keep this address.

Use the IP address, at least at first. `http://storyteller.local:8000` should
reach the same server once [that name is published](server.md#publish-storytellerlocal),
but whether the X3 can look the name up is unconfirmed.

The connection isn't encrypted, so keep port 8000 on the LAN. Don't forward it
on the router.

**Back up** the `readeck-data` volume. It holds the articles, the database and
`config.toml`, whose secret key must not change or be shared:

```bash
docker compose stop
docker compose cp readeck:/readeck ~/readeck-backup-$(date +%F)
docker compose start
```

**Update** with `docker compose pull && docker compose up -d`, after a backup.

## 2. Firefox

1. Install the [Readeck add-on](https://addons.mozilla.org/en-US/firefox/addon/readeck/).
2. Open it, enter the address from step 1 and sign in when it asks. The exact
   screens weren't checked.
3. Open an article, click the add-on's button and save it.
4. Check that it shows up under **Unread** in Readeck, with its text.

Without the add-on, you can paste a link in Readeck's own page instead. The
server then fetches the article itself, which can fail on pages that need you to
be signed in.

## 3. X3

Use CrossInk Nightly **2.1.0.63 or later**. Older builds can download and open
articles, but Readeck refuses the reading progress they send. To get it, set
`Settings > System > Advanced > Update Channel` to Nightly.

### Install the plugin

1. Set `Settings > System > Plugins` to **Enabled**.
2. Open `Home > Plugins > Plugin Hub`, choose **Download** and join Wi-Fi.
3. Open **Plugin Hub** again, find **Readeck** and download it.

If the Hub doesn't work, download `readeck.zip` from the
[plugin's releases](https://github.com/TranquilMarmot/crosspoint-readeck/releases)
and unzip it on the SD card, so that you have `/plugins/readeck/manifest.json`.

### Sign in

1. On the X3, open `Home > File Transfer > Join a Network`. Leave that screen
   open.
2. On a computer on the same Wi-Fi, open the address the X3 shows, then
   **Plugins**, and scroll to **Readeck**.
3. Enter `http://<server's LAN IP>:8000` as the server and click **Sign in**.
4. Follow the link it shows to Readeck, enter the code and click **Authorize**.

The sign-in is saved on the SD card, so treat the card like a password. The
plugin's settings there also have:

- **Always download:** tags whose articles are all fetched when you click
  **Sync now**. Nothing is fetched on a schedule.
- **Ignore:** tags to leave out.
- **Archive articles finished on the reader.**

### Read

1. Open `Home > Plugins > Readeck` and join Wi-Fi.
2. Pick **Unread**, another list or a tag, then select an article to download it.
3. Leave the plugin. The X3 restarts to Home, which is normal.
4. Open the article from `Home > Browse Files`, in the `Readeck` folder. This
   needs no Wi-Fi.

<img src="https://github.com/andre5542/crossInk-storyteller/raw/main/docs/images/plugins/readeck-browse.png" width="700" alt="The Readeck plugin on the emulator: lists and tags, unread articles, and a finished download" />

<img src="https://github.com/andre5542/crossInk-storyteller/raw/main/docs/images/plugins/readeck-article.png" width="700" alt="Two made-up articles open in the reader, with a picture and a code sample" />

Progress goes back to Readeck when the X3 sleeps on the article, or the next
time it is on Wi-Fi. It doesn't show there the moment you close the article.

## If something fails

| Problem | Try |
|---|---|
| The X3 can't reach Readeck | Open the same address on a phone on the same Wi-Fi. If that works too, use the IP address instead of the name |
| Readeck isn't in the plugin list | Check that plugins are enabled and that the folder isn't nested (`/plugins/readeck/readeck/`) |
| The sign-in code expired | Click **Sign in** again for a new one |
| A very long article restarts the X3 | Open it once more. A huge Wikipedia page did this in the emulator, then opened |
| Progress stays at 0% in Readeck | Check that the build is 2.1.0.63 or later, then let the X3 sleep on the article near Wi-Fi |

## What was tested

In CrossInk's X3 emulator on December 22, 2026, against a Readeck server built
from source, with plugin 0.1.1:

| Step | Emulator | Real X3 and server |
|---|---|---|
| Listing and downloading 12 articles | Works | Not tried |
| Opening them with Wi-Fi off | Works. One huge page needed a second try | Not tried |
| Reading progress back to Readeck | Works, with the fix in 2.1.0.63 | Not tried |
| Sign-in with a code | Works through the X3's web server, without clicking through the page itself | Not tried |
| Readeck in Docker, with this compose file | Not tried. Only the file's syntax was checked | Not tried |
| The Firefox add-on | Not tried | Not tried |
| Installing from Plugin Hub | Not tried: the plugin was copied to the card. The Hub's catalog lists it as compatible | Not tried |
| **Sync now**, tags and highlights | Not tried | Not tried |

Sources: Readeck's [configuration page](https://readeck.org/en/docs/configuration)
and source code, the [plugin's README](https://github.com/TranquilMarmot/crosspoint-readeck#readme)
and CrossInk's [plugin guide](https://github.com/andre5542/crossInk-storyteller/blob/main/docs/sd-plugins.md).
