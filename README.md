# Discord Drover Phoenix

Run [Discord Drover](https://github.com/aymanHS-code/discord-drover-mac)'s voice fix in **Discord Phoenix**, the new Rust-based Discord app for macOS.

Phoenix isn't Electron, so Drover's own installer can't wrap it. This repo builds a signed copy of Phoenix that loads Drover's voice hook at launch. Your installed Phoenix is never modified; the copy lives at `~/Applications/Discord-Drover-Phoenix.app`.

This repo contains none of Drover's code. `build.sh` downloads Drover from its own repository at a pinned commit and builds its hook from there.

## Requirements

- macOS on Apple silicon
- Discord with Phoenix turned on (Settings → Phoenix)
- Xcode Command Line Tools (`xcode-select --install`)
- An **Apple Development** signing certificate in your keychain. A free Apple Developer account is enough: sign into Xcode with your Apple ID (Settings → Accounts), then Manage Certificates → + → Apple Development.

## Build

Quit Discord first; the copy shares its data folder.

```bash
git clone https://github.com/browneie/discord-drover-pheonix.git
cd discord-drover-pheonix
./build.sh
```

It copies Phoenix, adds the launcher and Drover's hook, signs everything with your certificate and opens the copy.

## First launch

- If the window stays blank or the app quits, give **Discord-Drover-Phoenix.app** Full Disk Access (System Settings → Privacy & Security → Full Disk Access). macOS only lets the original Discord app into Discord's data folder otherwise.
- Keybinds need Accessibility and Input Monitoring for the copy, in the same settings pane.
- To check that Drover is active, join a voice channel and run `grep drover-packet /tmp/discord-drover.log`.

## After a Phoenix update

Run `./build.sh` again. It always builds from the newest Phoenix version installed.

## How it works

- `phoenix_launcher.c` replaces the copy's main executable. It loads `phoenix_shim.dylib` and Drover's `drover_direct.dylib` with `DYLD_INSERT_LIBRARIES`, then starts the real Phoenix binary.
- `phoenix_shim.c` clears `DYLD_INSERT_LIBRARIES` once loaded, so Phoenix's helper processes don't inherit it.
- `entitlements.plist` lets the re-signed binary load the hook.

## Uninstall

Delete `~/Applications/Discord-Drover-Phoenix.app`.

## Credits and warnings

- Discord Drover for macOS: [aymanHS-code/discord-drover-mac](https://github.com/aymanHS-code/discord-drover-mac). Original Windows Drover: [hdrover/discord-drover](https://github.com/hdrover/discord-drover).
- Not affiliated with Discord. Modifying the client may break Discord's Terms of Service. Use at your own risk.
- The copy is signed with your own certificate. Don't share the built app: the signature identifies you.
