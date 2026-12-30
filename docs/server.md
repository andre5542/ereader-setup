# Server

## New server

This part is for a new machine that is also a NAS.

- Before you choose it, make sure that every image you need supports its processor. My Storyteller image is for x86-64 only.
- Put the databases of the apps on an SSD, and keep separate backups.
- OpenMediaVault needs Debian. The commands below are for Arch, so the package names can differ.
- A slow machine is enough if [another computer does the alignment](#on-another-computer).

## Storyteller

[`server/compose.yaml`](../server/compose.yaml) uses my fork's image, `ghcr.io/andre5542/storyteller:latest`. It follows the Storyteller 3 beta and [adds features](https://github.com/andre5542/storyteller/blob/main/docs/fork-changes.md#server-changes) such as highlight sync and reading stats.

<img src="images/storyteller-stats.png" width="700" alt="Reading stats: this week, the streak, a calendar of 12 months, and the time for each book and device" />

_The reading stats of the fork, with made-up data._

Install Docker, then start the server from the `server/` folder:

```bash
sudo pacman -S --needed docker docker-compose
sudo systemctl enable --now docker
openssl rand -base64 32 > STORYTELLER_SECRET_KEY.txt
sudo docker compose up -d
```

Make the key only once, keep a copy, and never commit it. Then open `http://localhost:8001` and create the admin account.

<img src="images/storyteller-library.png" width="700" alt="The library on Storyteller's website, with nine books" />

_The library on Storyteller's website, with test books._

### Running the fork's server image

If you already run Storyteller, change the `image:` line in your compose file to the image above. The upgrade changes the database, and you cannot go back to Storyteller 2.14 or older with the same database. So make a backup first:

1. Stop the container.
2. Copy `storyteller.db`, `storyteller.db-wal`, `storyteller.db-shm`, and the compose file to another folder. The books stay in place.
3. Run `sudo docker compose pull`, then `sudo docker compose up -d`.
4. Read the log until the migrations finish: `sudo docker compose logs -f`.

To go back, restore the copied files. To stay on one build, use its [commit tag](https://github.com/andre5542/storyteller/pkgs/container/storyteller) instead of `latest`.

### Build the image yourself

You only need this for your own changes, or for a server that is not x86-64. Build on a machine with the same processor type as the server and enough memory, because a small NAS can run out of memory. The first setting below skips about 2 GB of test files.

```bash
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://github.com/andre5542/storyteller.git
cd storyteller
docker build --build-arg BASE_TAG=main -t storyteller-fork .
docker save storyteller-fork | ssh <server> docker load
```

## Alignment

To line up the audio with the text, a small speech model listens to the audiobook, then Storyteller matches the result to the book. The settings are in `Settings > Processing > Alignment`.

Storyteller chooses the model from the language of the book, so make sure that the language is right before you align. There is a small model for English, French, and about 15 other languages. The other languages use a much larger one.

### On this server

This is the default. Set `Device` to `CPU`, unless the container has a GPU that works. A server that you upgraded from Storyteller 2 can still have `GPU (WebGPU)`, which is much slower than the CPU when there is no graphics card.

Try one book. If it is too slow, or if the server runs out of memory, use another computer.

### On another computer

The other computer does the speech part with [ghost-story](https://github.com/andre5542/storyteller/blob/main/libraries/ghost-story/README.md), Storyteller's own tool. It needs ffmpeg and Node 24 or later.

```bash
sudo pacman -S --needed nodejs npm ffmpeg
openssl rand -hex 32    # makes the API key
npx --allow-scripts=onnxruntime-node @storyteller/ghost-story@latest \
  serve --device cpu --api-key <the key>
```

In Storyteller, set `Transcription location` to `On another server`. Enter `http://<that computer's address>:8765` and the key, then press `Test connection`. It answers "Connected, runs on CPU".

- For an NVIDIA GPU, use `--device cuda`. For AMD or Intel, try `--device webgpu`, and compare it with the CPU on the same short book, because it can be slower.
- If the computer is off during an alignment, the book fails. With `Take over when that server is down` on, the server does the work itself, but more slowly.
- The connection is not encrypted. Use a home or Tailscale address, and only let the server reach port 8765.

## Tailscale

```bash
sudo pacman -S --needed tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up
```

In the Tailscale admin console, turn off key expiry for the server. You do not need to open a port on the router. If you add an access rule so that the relay can only reach Storyteller's port, add it to your policy. If you replace the policy, you can lock out your other devices.

## Publish `storyteller.local`

With this name, the e-readers use the same address at home and away. First give the server a fixed address in your router's DHCP settings. Then run this from the `server/` folder:

```bash
sudo pacman -S --needed avahi
sudo systemctl enable --now avahi-daemon
sudo cp storyteller-mdns.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now storyteller-mdns
```

If you have a firewall, allow UDP 5353 and TCP 8001 from the home network.

## More

- [Storyteller's self-hosting guide](https://storyteller.sh/docs/installation/self-hosting), for version 2
- [Alignment on another computer](https://github.com/andre5542/storyteller/blob/main/applications/docs/docs/tut-offloading.mdx), for version 3
- [How the new aligner works](https://github.com/andre5542/storyteller/blob/main/applications/docs/blog/20260920_quartznet.mdx)
