# Saved articles with Readeck

Save an article in Firefox, then read it on the Xteink or the Kindle without Wi-Fi. [Readeck](https://readeck.org/), a small server that runs next to Storyteller, keeps the articles. A plugin on each reader downloads them.

These steps are for the home network. The phone relay does not forward Readeck's port, 8000, unless you add it, and I have not tried that.

## 1. Server

You need Docker, as in [the server guide](server.md#storyteller). From the [`server/readeck/`](../server/readeck/compose.yaml) folder:

```bash
sudo docker compose up -d
```

1. Open `http://<server's IP address>:8000` and create your account immediately. The first account is the admin, and until you make it, anyone on your network can.
2. If you have a firewall, allow TCP 8000 from the home network. Do not open the port on the router, because the connection is not encrypted.
3. Give the server a fixed address in your router's DHCP settings.

To update, make a backup first, then run `sudo docker compose pull` and `sudo docker compose up -d`. The backup contains a secret key, so keep it private:

```bash
sudo docker compose stop
sudo docker compose cp readeck:/readeck ~/readeck-backup-$(date +%F)
sudo docker compose start
```

## 2. Firefox

1. Install the [Readeck add-on](https://addons.mozilla.org/en-US/firefox/addon/readeck/).
2. Open it, enter the address from step 1, and sign in.
3. Open an article, click the add-on's button, and save it.
4. In Readeck, make sure that the article is in `Unread` with its text.

You can also paste a link in Readeck itself. The server then gets the page without your sign-ins, so this can fail on sites that need an account.

## 3. Xteink

You need CrossInk Nightly 2.1.0.72 or later. To get it, set `Settings > System > Advanced > Update Channel` to `Nightly`, then choose `Check for Updates`.

1. Set `Settings > System > Plugins` to `Enabled`.
2. In `Home > Plugins > Plugin Hub`, choose `Download`. Then open Plugin Hub and download Readeck.
3. In `Home > Articles`, choose `Sign in to Readeck`. The address and the account start as your Storyteller ones, on port 8000. Correct them if they are different, then choose `Sign In`.
4. Choose `Download articles`, and select the articles that you want.

The articles stay in their own list, apart from the books. When you close one, your progress goes to Readeck the next time the reader is on Wi-Fi. To archive an article, hold Select on it.

Later Nightlies also have `Sync`, which downloads all the unread articles with the tags that you choose. [CrossInk's page about Readeck](https://github.com/andre5542/crossink-storyteller/blob/main/docs/sd-plugins.md#example-articles-saved-in-readeck) explains it.

<img src="https://github.com/andre5542/crossink-storyteller/raw/main/docs/images/articles/list.png" height="400" alt="The Articles screen, with two articles and how far one was read" />

If Plugin Hub does not work, download `readeck.zip` from the [plugin's releases](https://github.com/TranquilMarmot/crosspoint-readeck/releases). Unzip it on the SD card, so that you have `/plugins/readeck/manifest.json`.

## 4. Kindle

You need KOReader with the Storyteller plugin 1.3.6 or later, as in [Devices](devices.md#kindle).

### Install

1. Choose `Storyteller > Install the Readeck plugin`, then `Install` and `Restart`. Readeck is then in the tools menu, next to Storyteller.
2. In KOReader's file browser, press `+`, then `New folder`, and make a folder for the articles. Put nothing else in it, because the plugin can delete files there.

<img src="images/readeck-kindle-install.png" width="800" alt="KOReader: the Install the Readeck plugin entry, its question, the result with a Restart button, and Readeck in the tools menu" />

To update it later, choose `Storyteller > Readeck plugin updates`. Nothing updates it by itself.

### Set up

In `Readeck > Settings`:

1. In `Configure Readeck server`, enter `http://<server's IP address>:8000`.
2. In `Article selection`, set `Download folder` to your new folder.
3. In `Authentication`, choose `Authorize with OAuth`. Open the address on your phone or computer, and enter the code.
4. In `Article actions`, turn off `Process completion actions when syncing`. If you leave it on, each sync archives the articles that you finished or put on hold, and removes them from the Kindle.
5. In `Article actions`, turn on `Sync reading progress to Readeck (beta)`. If it is off, progress does not sync.
6. Leave `Remove local files missing from Readeck` off, unless you want an article that you archive somewhere else to leave the Kindle too.

<img src="images/readeck-kindle-setup.png" width="800" alt="KOReader: signing in with a code, four downloaded articles, and the Article actions settings as advised" />

### Read

Choose `Readeck > Synchronize articles with server`. It downloads the 30 newest articles that are not archived. To get only some, set a tag in `Article selection > Only download articles with tag`. Then open an article from the folder.

Choose the same entry again to send your progress and highlights. When you are done with your finished articles, choose `Readeck > Process finished/read articles` to archive them and remove them from the Kindle.

<img src="images/readeck-kindle-article.png" width="540" alt="The Readeck menu in KOReader, and an article with highlights after a link and in italics" />

Some things work differently from what you may expect:

- Progress only moves forward. If you go back a few pages, the plugin does not send it.
- The Kindle and Readeck exchange whole percentages, so the page can be slightly off in a long article.
- A highlight that you delete on the Kindle comes back at the next sync, unless you delete it in Readeck first.
- An article that you delete from the folder comes back, unless you also archive or delete it in Readeck.

### Why this fork

The plugin is [my fork](https://github.com/andre5542/readeck-koplugin/blob/main/docs/fork-changes.md) of [viktomas's version](https://github.com/viktomas/readeck.koplugin) of [iceyear's plugin](https://github.com/iceyear/readeck.koplugin). In a test with 8 highlights after links and in italics, the original saved 3 correctly, and this one saved all 8.

## If something fails

| Problem | Try |
|---|---|
| The reader cannot connect to Readeck | Open the same address on a phone on the same Wi-Fi. Use the IP address and not a name. |
| Readeck is not in the X3's plugin list | Make sure that plugins are enabled and that the folder is `/plugins/readeck/`, not `/plugins/readeck/readeck/`. |
| The sign-in code expired | Sign in again to get a new code. |
| The Kindle's Storyteller menu has no Readeck entry | Update the Storyteller plugin in `Storyteller > Plugin updates`, then restart KOReader. |
| Readeck is not in KOReader's tools menu | Restart KOReader, and look on the second page of the menu. |

## What is tested

The Articles screen works on my X3, with Readeck on my server. The Kindle steps only ran in KOReader on a computer, on December 23 and 27, 2026: installation, sign-in, download, highlights, and progress all worked. They still need a test on a real Kindle.
