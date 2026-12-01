# What syncs

| | Reading position | Highlights and notes |
|---|---|---|
| Phone (Storyteller+) | With the Storyteller server | Stay in the app |
| Kindle (KOReader) | With the server through the plugin | Stay in KOReader |
| Xteink (CrossInk branch) | With the server; simulator-tested only | Stay on the device until a notes sync is set up |

## Switching devices offline

A device must reach the server to share its position. After listening offline,
open the phone app while connected before continuing on an e-reader, then check
the position there. Offline upload behaviour hasn't been tested here.

## Notes sync (proposed)

First trial: [CrossPoint Sync](https://github.com/crosspoint-reader/crosspoint-sync),
self-hosted. Its KOReader plugin was found to upload highlights only. CrossInk's
2.0.0 changelog describes two-way clipping sync. The phone would need app work.
Check that it works alongside Storyteller position sync before relying on it.

## BookBridge

Only needed for readers that speak KOReader sync and can't talk to Storyteller,
such as stock CrossPoint. See [BookBridge](https://github.com/cporcellijr/bookbridge).
The CrossInk branch syncs with Storyteller directly.
