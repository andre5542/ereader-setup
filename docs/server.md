# Server

These steps follow the Storyteller **2.x** docs. The 3.0 beta has a different
aligner, so check its docs if you move to it.

## New server

The server will also act as a NAS. Before choosing a machine, check that every
image you need supports its processor architecture. On a low-power machine,
transcription may need to run on another computer; see Storyteller's
[resource guide](https://storyteller-platform.dev/docs/installation/resources/).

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

Open `http://localhost:8001` and create the admin account. Once it works,
replace `latest` with the exact version tag you tested.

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

This lets e-readers use the same address at home. Give the server a fixed LAN
IP (DHCP reservation), then:

```bash
sudo pacman -S --needed avahi
sudo systemctl enable --now avahi-daemon
sudo cp storyteller-mdns.service /etc/systemd/system/
sudoedit /etc/systemd/system/storyteller-mdns.service   # set the LAN IP
sudo systemctl daemon-reload
sudo systemctl enable --now storyteller-mdns
```

If you run a firewall, allow UDP 5353 and TCP 8001 from the LAN.

## whisper.cpp

Storyteller transcribes the audio to line it up with the text. It can do that
itself, or send it to a separate whisper.cpp server.

**Try the built-in CPU engine first.** GPU support varies by card, and
Storyteller's docs warn that Vulkan is often slower than CPU only. If you try a
GPU, time the same short book both ways.

For English start with `tiny.en`; for other languages, `large-v3-turbo`. If
alignment is poor with a tiny model, use a larger one.

### Option A: Storyteller's Vulkan image

In `compose.yaml`, use the `latest-vulkan` image and add:

```yaml
    devices:
      - /dev/dri:/dev/dri
    group_add:
      - render
      - video
```

### Option B: separate whisper.cpp server

```bash
sudo pacman -S --needed base-devel git cmake ffmpeg \
  vulkan-icd-loader vulkan-headers shaderc spirv-headers
git clone https://github.com/ggml-org/whisper.cpp.git
cd whisper.cpp
sh ./models/download-ggml-model.sh tiny.en
cmake -B build -DGGML_VULKAN=1      # leave out the flag for CPU only
cmake --build build -j --config Release
./build/bin/whisper-server -m models/ggml-tiny.en.bin \
  --host 172.17.0.1 --port 8080 \
  --inference-path /audio/transcriptions --convert --suppress-nst
```

For Vulkan, also install the driver package for your GPU. The Arch package
list is untested. The server has no login in this setup, so
don't expose it to your network. `172.17.0.1` is Docker's usual host address on
Linux; check yours with `ip -4 addr show docker0`. A firewall may need to allow
the container's network to reach port 8080.

In Storyteller's **Transcription settings**:

| Setting | Value |
|---|---|
| Transcription engine | `whisper.cpp (remote)` |
| Base URL | `http://host.docker.internal:8080` |
| API key | empty |

`compose.yaml` already maps `host.docker.internal`.

- `--suppress-nst` is required by Storyteller's guide.
- More than one processor can be much faster but may hurt alignment.
- For a different machine, bind to its LAN or Tailscale address and use that
  address in Base URL. Restrict who can reach the port.

### Option C: ghost-story

Storyteller's wrapper installs and runs whisper.cpp. It needs Node 24 or newer.
Pick the variant that matches your system.

```bash
npm install -g @storyteller/ghost-story
ghost-story install binary linux-x64-vulkan   # or linux-x64-cpu
ghost-story install model tiny.en
ghost-story server --variant linux-x64-vulkan -m tiny.en \
  --host 172.17.0.1 --port 8080 --processors 1
```

Set `--processors` yourself: the fork's docs and code showed different
defaults. Use the same Storyteller settings as option B.

## References

- [Self-hosting](https://storyteller-platform.dev/docs/installation/self-hosting/)
- [GPU acceleration](https://storyteller-platform.dev/docs/installation/gpu-configuration/)
- [Compiling whisper.cpp for remote transcription](https://storyteller-platform.dev/docs/community-guides/remote-transcription-compiled-whisper/)
- [ghost-story](https://storyteller-platform.dev/libraries/ghost-story/) (newer commands than the 2.x steps above)
