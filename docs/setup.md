# Set up from scratch

Do the steps in order. Each links to the detailed page.

## 0. Get the pieces

```bash
git clone git@github.com:andre5542/ereader-setup.git
cd ereader-setup
./bootstrap.sh            # clones the repos in components.txt into components/
```

Pass names to fetch only some: `./bootstrap.sh storyteller-kokoro`. Branches and
tags are pinned in [`components.txt`](../components.txt).

## 1. Server

Install Docker and Docker Compose, then follow [server.md](server.md): start
Storyteller, create the admin account, add Tailscale, and optionally publish
`storyteller.local` and choose [where alignment runs](server.md#alignment).

## 2. Phone

Install Storyteller+ with [Obtainium](https://obtainium.imranr.dev/), pointing it at
[andre5542/storyteller](https://github.com/andre5542/storyteller). Obtainium
keeps it up to date. Then set up the relay in
[devices.md](devices.md#phone-relay).

## 3. Kindle

KOReader needs a jailbroken Kindle. Follow
[kindlemodding.org/jailbreaking](https://kindlemodding.org/jailbreaking/) for
your model and firmware first, then install KOReader and set up the plugin and
the `.local` patch in [devices.md](devices.md#kindle).

## 4. Xteink (optional)

Install CrossInk's stable release (tested on an X3) as its
[installation guide](https://github.com/andre5542/crossInk-storyteller/blob/main/docs/installation.md#installing-this-storyteller-fork)
says. Nightlies are untested; try them in `components/crosspoint-simulator`
first. Flashing real hardware is at your own risk. See
[devices.md](devices.md#xteink-crossink).

## 4b. Garmin watch (optional, alpha)

WatchShelf has only run in Garmin's simulator. It needs the fork's server
image. See its
[install steps](https://github.com/andre5542/WatchShelf/blob/main/docs/storyteller-install.md).

## 4c. Articles saved in Firefox (optional)

Read them on the Xteink or the Kindle with Readeck, a second small server. Not
yet tried on a real device. Follow [readeck.md](readeck.md).

## 5. AI narration (optional)

```bash
cd components/storyteller-kokoro
./setup.sh
```

Then follow its README to set credentials and run the worker. See
[audiobooks.md](audiobooks.md).
