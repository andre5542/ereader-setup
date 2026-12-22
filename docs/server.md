# Server

These steps are for the fork's image or the Storyteller **3** beta. Both line
books up with the CTC aligner only: the older Whisper aligner was removed in
3.0.0-beta.69, and from the fork's image on December 21, 2026. The stock `latest`
image is still Storyteller 2.14, which uses its own built-in Whisper and has
none of the settings under [Alignment](#alignment).

## New server

The server will also act as a NAS. Before choosing a machine, check that every
image you need supports its processor architecture. A low-power machine can hand
the heaviest part of alignment to another computer, see [Alignment](#alignment).

For NAS software, OpenMediaVault runs on Debian, so install that first rather
than Arch. The Tailscale and mDNS commands below are for Arch; package names and
commands differ on Debian. Keep app databases on an SSD and keep separate
backups.

## Storyteller

Install Docker (`sudo pacman -S --needed docker docker-compose`, then
`sudo systemctl enable --now docker`). Use [`server/compose.yaml`](../server/compose.yaml). From the `server/` folder:

```bash
openssl rand -base64 32 > STORYTELLER_SECRET_KEY.txt   # once; never commit it
docker compose up -d
```

Open `http://localhost:8001` and create the admin account. Then switch to the
fork's image, see [Running the fork's server image](#running-the-forks-server-image).

## Running the fork's server image

The fork's server has features the stock image lacks (reading stats, a sync log,
position fixes, OPDS cover fixes), so build and run its image from `main`
instead of the stock `latest`.

1. **Fetch the LFS files the image needs.** The repo keeps about 2 GB of test
   fixtures in Git LFS, and the build only needs the aligner prebuilds. Without
   them the install falls back to compiling a source folder that isn't in the
   image yet and fails.

   ```bash
   git lfs install --local
   git lfs pull --include="libraries/align/prebuilds/**,libraries/epub/vendors/**"
   ```

2. **Build on a machine with enough RAM.** A small NAS can run out of memory
   during the Next.js build. Use the same CPU architecture as the server.

   ```bash
   docker build --build-arg BASE_TAG=main \
     --build-arg CI_COMMIT_TAG=fork-<short-sha> \
     -t storyteller-fork:<short-sha> .
   ```

3. **Move it to the server.** Either push to a registry, or pipe it over ssh:

   ```bash
   docker save storyteller-fork:<short-sha> | ssh <server> docker load
   ```

4. **Back up the database first.** Upgrades run migrations forward only. Stop
   the container, then copy `storyteller.db`, `storyteller.db-wal` and
   `storyteller.db-shm` plus your compose file to a dated folder. The book files
   stay where they are.

5. **Switch the image** in `compose.yaml` to `storyteller-fork:<short-sha>` and
   run `docker compose up -d`. Check the logs until the migrations finish.

To roll back, restore the backed-up database files and point the image back at
the previous tag.

After uploading a book, if its cover is missing, rescan that book
(`POST /api/v2/books/<uuid>/scan`). Upload processing may look for the epub at
its old location after moving it.

## Alignment

To line audio up with text, Storyteller runs a small speech model over the
audiobook, then matches the result to the book. Only the first part can run on
another computer. The settings are in **Settings > Processing > Alignment**,
under **Transcription location**.

The default model covers English, French and about 15 other languages. Other
languages use a much larger one. Storyteller picks it from the book's language,
so check that the language is right before aligning.

### On this server (default)

Nothing to install. Set **Device** to **CPU** unless the container has a working
GPU. Servers upgraded from Storyteller 2 can be left on **GPU (WebGPU)**, which
is far slower than the CPU when there is no graphics card.

Try one book this way first. If it's too slow, or the server runs out of memory,
use another computer.

### On another computer

[ghost-story](https://github.com/andre5542/storyteller/blob/main/libraries/ghost-story/README.md),
Storyteller's own tool, does the speech model part there. It needs Node 24 or
newer and ffmpeg. On Arch:

```bash
sudo pacman -S --needed nodejs npm ffmpeg
node --version          # must be 24 or newer
openssl rand -hex 32    # makes an API key; keep it for the next steps
npx --allow-scripts=onnxruntime-node @storyteller/ghost-story@latest \
  serve --device cpu --api-key <the key>
```

It prints the addresses it listens on, port 8765. The first book also downloads
the model. Then in Storyteller:

| Setting | Value |
|---|---|
| Transcription location | On another server |
| Server URL | `http://<that computer's address>:8765` |
| API key | the key from above |

Press **Test connection**. It should answer "Connected, runs on CPU".

- For a GPU, use `--device cuda` (NVIDIA) or try `--device webgpu` (AMD, Intel).
  Time the same short book on the CPU too, because WebGPU can be slower.
- The computer must be on while a book is being aligned, or that book fails. It
  can be off the rest of the time.
- The connection isn't encrypted. Use a LAN or Tailscale address, and allow TCP
  8765 only from the server.

## Tailscale (Arch)

```bash
sudo pacman -S --needed tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up
```

Turn off key expiry for the server in the admin console. No router port
forwarding is needed. Optionally, use a Tailscale access rule so the relay can
reach only the server's Storyteller port. Merge it into your existing policy
instead of replacing the policy, so you don't lock out other devices.

## Publish `storyteller.local`

This lets e-readers use the same address at home. The unit publishes the
server's current LAN address by itself (give the server a DHCP reservation so it
doesn't change):

```bash
sudo pacman -S --needed avahi
sudo systemctl enable --now avahi-daemon
sudo cp storyteller-mdns.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now storyteller-mdns
```

If you run a firewall, allow UDP 5353 and TCP 8001 from the LAN.

## References

- [Self-hosting](https://storyteller-platform.dev/docs/installation/self-hosting/)
- [Offloading transcription](https://github.com/andre5542/storyteller/blob/main/applications/docs/docs/tut-offloading.mdx) (Storyteller 3)
- [About the CTC aligner](https://github.com/andre5542/storyteller/blob/main/applications/docs/blog/20260920_quartznet.mdx)
