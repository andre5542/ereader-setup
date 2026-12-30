# Set up from scratch

Do the steps in order. Only the server and one device are necessary.

## 1. Server

Follow [the server guide](server.md): install Storyteller, create the admin account, and add Tailscale. If you want to use the e-readers at home without the phone, also [publish `storyteller.local`](server.md#publish-storytellerlocal).

## 2. Phone

Install [Obtainium](https://obtainium.imranr.dev/) and add `https://github.com/andre5542/storyteller` to it. It installs Storyteller+ and keeps it up to date. Then [set up the relay](devices.md#phone-relay).

## 3. Kindle

KOReader needs a jailbroken Kindle. Follow [kindlemodding.org](https://kindlemodding.org/jailbreaking/) for your model and firmware, install KOReader, then [add the plugin and the `.local` patch](devices.md#kindle).

## 4. Xteink

[Install the stable CrossInk release](https://github.com/andre5542/crossink-storyteller/blob/main/docs/installation.md#installing-this-storyteller-fork), then [connect it to the server](devices.md#xteink). If you flash real hardware, you do it at your own risk.

## 5. Extras

- [Garmin watch](https://github.com/andre5542/WatchShelf/blob/main/docs/storyteller-install.md), which needs the fork's server
- [Articles saved in Firefox](readeck.md), on the Xteink or the Kindle
- [AI narration](audiobooks.md) for books with no audiobook

## Get the source code

This step is only for changes to the code. It clones the repositories in [`components.txt`](../components.txt) into `components/`. To clone only some, add their names to the last command.

```bash
git clone https://github.com/andre5542/ereader-setup.git
cd ereader-setup
./bootstrap.sh
```
