# Saved articles with Readeck

Save an article in Firefox, read it on the Xteink or the Kindle without Wi-Fi.
[Readeck](https://readeck.org/) keeps the articles on the server. A plugin in
CrossInk and one in KOReader download them. The Xteink needs no other firmware
and no reboot into one.

These steps are for home Wi-Fi. Reaching Readeck away from home through the
phone relay isn't set up: the relay doesn't forward port 8000 by default, and
this hasn't been tried.

**Not yet tried on a real server, X3 or Kindle.** See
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

## 4. Kindle

Needs KOReader, see [devices.md](devices.md#kindle). The plugin is
[andre5542/readeck-koplugin](https://github.com/andre5542/readeck-koplugin), this
setup's fork of [viktomas's plugin](https://github.com/viktomas/readeck.koplugin),
itself a fork of [iceyear's](https://github.com/iceyear/readeck.koplugin).
[What it adds](https://github.com/andre5542/readeck-koplugin/blob/main/docs/fork-changes.md).
Know this before you install it:

- **No releases.** The fixes over iceyear's plugin come mostly from one author,
  viktomas. Nothing updates it by itself: to update, choose
  `Storyteller > Readeck plugin updates`.
- **Why not the original:** it saves the wrong words, or nothing, for many
  highlights after a link or italics. In the same test it got 3 of 8 right, and
  viktomas's version, which this fork keeps, got 8 of 8.
- **Finished articles leave the Kindle** at the next sync unless you change a
  setting, see [Change these settings first](#change-these-settings-first).

### Install

With the Storyteller plugin **1.3.8 or later**, on the Kindle:

1. If the version in `Storyteller > Plugin updates` is older, update it there
   first.
2. Choose `Storyteller > Install the Readeck plugin`, then **Install**. It
   needs Wi-Fi with Internet access.
3. Choose **Set up**. Check the address: it is Storyteller's server with port
   8000. The other lines already have the values this guide recommends. Tap a
   line to change it.
4. Choose **Sign in** and enter your Readeck password. It isn't saved on the
   Kindle. Or choose **Use a code** and approve the code on your phone.
5. Choose **Restart**. Readeck is then in the tools menu (the crossed tools),
   next to Storyteller, sometimes on a second page. Go on to [Read](#read-1).

<img src="images/readeck-kindle-set-up.png" width="800" alt="KOReader: the question after the install, the address and settings, the sign-in, and the result with a Restart button" />

Later, `Storyteller > Set up Readeck` changes the address or signs in again. The
articles go to a `Readeck` folder. Use it for nothing else: the plugin can
delete files in it.

If Readeck is already there, the entry reads **Readeck plugin updates**. An
update keeps the settings, the sign-in and the articles. A download that fails
changes nothing.

### Install by hand

Only if the steps above don't work:

1. Download [the fork's `main`](https://github.com/andre5542/readeck-koplugin/archive/refs/heads/main.zip)
   and unzip it.
2. Open the unzipped folder. Copy only the `readeck.koplugin` folder **inside
   it** to `koreader/plugins/` on the Kindle, so that you have
   `koreader/plugins/readeck.koplugin/main.lua`.
3. Restart KOReader. Then choose `Storyteller > Set up Readeck`, or follow the
   next two sections.

### Sign in by hand

Skip this if you used **Set up**. First create an empty folder for the articles:
press **+** at the top right of KOReader's file browser, then **New folder**.

1. In `Readeck > Settings > Configure Readeck server`, set the server URL to
   `http://<server's LAN IP>:8000`.
2. In `Readeck > Settings > Article selection`, set **Download folder** to the
   folder you made for the articles.
3. Open `Readeck > Settings > Authentication > Authorize with OAuth`. On your
   phone or computer, open the address it shows (or scan **Show QR**), enter the
   code and authorize.

### Change these settings first

**Set up** already did the first two. In `Readeck > Settings > Article actions`:

| Setting | Default | Set it to | Why |
|---|---|---|---|
| **Process completion actions when syncing** | On | **Off** | Otherwise a sync archives every article marked Finished **or On hold** in Readeck and removes it from the Kindle. Highlights are sent first |
| **Sync reading progress to Readeck (beta)** | Off | **On** | Otherwise no progress goes either way |
| **Remove local files missing from Readeck** | Off | Leave it off | On, it removes articles that you archived or deleted elsewhere |

Then finished articles stay until you choose `Readeck > Process finished/read
articles`. That archives them in Readeck, marks them 100% read and removes them
from the Kindle.

To send highlights without a full sync, turn on `Highlights > Sync highlights
when closing a document`. It only works while the Kindle is on Wi-Fi.

<img src="images/readeck-kindle-setup.png" width="800" alt="KOReader: signing in with a code, four downloaded articles, and the Article actions settings as advised" />

### Read

1. Choose `Readeck > Synchronize articles with server`. It downloads the 30
   newest articles that aren't archived. There is no list to pick from: to
   choose, set a tag in `Article selection > Only download articles with tag`.
2. Open an article from the download folder. This needs no Wi-Fi.
3. Sync again to send progress and highlights. Nothing is sent when the Kindle
   sleeps.

<img src="images/readeck-kindle-article.png" width="540" alt="The Readeck menu in KOReader, and a made-up article with highlights after a link and in italics" />

Good to know:

- **Coming from the X3:** after a sync, the article opens on the page where the
  X3 left it. Whole percents are synced, so it can be off by a page in a long
  article.
- **Progress only moves forward.** Going back a few pages isn't sent.
- **A finished article** shows its last synced percentage in Readeck, not 100%,
  until you process it as above.
- **A highlight deleted on the Kindle comes back** at the next sync. Delete it
  in both places before you sync.
- **An article deleted from the folder comes back** as well, unless it's archived
  or deleted in Readeck.
- **Storyteller:** both plugins work side by side. The Storyteller plugin leaves
  Readeck's articles alone.

## If something fails

| Problem | Try |
|---|---|
| The X3 or the Kindle can't reach Readeck | Open the same address on a phone on the same Wi-Fi. If that works too, use the IP address instead of the name |
| Readeck isn't in the plugin list | Check that plugins are enabled and that the folder isn't nested (`/plugins/readeck/readeck/`) |
| The sign-in code expired | Click **Sign in** again for a new one |
| A very long article restarts the X3 | Open it once more. A huge Wikipedia page did this in the emulator, then opened |
| Progress stays at 0% in Readeck | Check that the build is 2.1.0.63 or later, then let the X3 sleep on the article near Wi-Fi |
| The Storyteller menu has no Readeck entry | Update the Storyteller plugin to 1.3.8 or later in `Storyteller > Plugin updates`, then restart KOReader |
| Readeck isn't in KOReader's tools menu | Restart KOReader. If you copied it by hand, check first that `koreader/plugins/readeck.koplugin/main.lua` exists, not `readeck-koplugin-main/` |

## What was tested

### X3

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

### Kindle

In KOReader's Linux build 2026.07.1 on December 23, 2026, without a screen,
against Readeck 0.23.6 built from source. The plugin's own tests that could run
there passed, and so did separate ones written for this guide. The code was read
first: it only contacts the Readeck server that you enter.

| Step | KOReader on Linux | Real Kindle |
|---|---|---|
| Installing and updating it from the Storyteller menu (tested December 27) | Works. A failed or damaged download changes nothing | Not tried |
| Sign-in with a code, or with an API token | Works | Not tried |
| **Set up** from the Storyteller menu: address, settings, sign-in with a password or a code (tested December 30) | Works. A failed sign-in changes nothing | Not tried |
| Downloading articles and reading them with the server off | Works | Not tried |
| Highlights and notes to Readeck and back, after links, in italics, in French | Works, 8 of 8 | Not tried |
| Progress to Readeck | Works, at the next sync | Not tried |
| Progress from Readeck, article open or closed | Works, with this fork's fix | Not tried |
| Finished articles with the settings above | They stay until you process them | Not tried |
| Beside the Storyteller plugin 1.3.0 | Works, nothing sent to Storyteller for these articles | Not tried |
| Speed, battery and Wi-Fi | Can't be tested there | Not tried |
| `http://storyteller.local:8000` with the `.local` patch | Not tried | Not tried |

Sources: Readeck's [configuration page](https://readeck.org/en/docs/configuration)
and source code, the [plugin's README](https://github.com/TranquilMarmot/crosspoint-readeck#readme),
the [KOReader plugin's README](https://github.com/andre5542/readeck-koplugin#readme)
and code, and CrossInk's [plugin guide](https://github.com/andre5542/crossInk-storyteller/blob/main/docs/sd-plugins.md).
