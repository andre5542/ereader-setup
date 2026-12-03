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
`storyteller.local` and set up transcription.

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

The CrossInk `feat/storyteller-sync` branch has **only been tested in the
simulator**, not on a real device. Build and test it in
`components/crosspoint-simulator` first; flashing real hardware is at your own
risk. See [devices.md](devices.md#xteink-crossink-featstoryteller-sync).

## 5. AI narration (optional)

```bash
cd components/storyteller-kokoro
./setup.sh
```

Then follow its README to set credentials and run the worker. See
[audiobooks.md](audiobooks.md).
