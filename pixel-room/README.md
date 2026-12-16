# Chiezu's Rice

A pink, pixel-art Arch Linux + Hyprland desktop where almost every part is hand-made in
[Quickshell](https://quickshell.outfoxxed.me/). It's a cozy room with little animal helpers: a bear
bakes your timers, a piggy runs the calculator, a fox paints, a mole looks after your files, and
Mochi the capybara lives in the bar.

![desktop](shots/desktop.png)

| | |
|---|---|
| ![launcher](shots/launcher.png) | ![music](shots/music.png) |
| ![calculator](shots/calculator.png) | ![oven](shots/oven.png) |
| ![aquarium](shots/aquarium.png) | ![shortcuts](shots/shortcuts.png) |
| ![wallpapers](shots/wallpapers.png) | ![emoji](shots/emoji.png) |
| ![burrow](shots/burrow.png) | ![lock](shots/lock.png) |
| ![quick settings](shots/panel.png) | ![volume](shots/volume.png) |
| ![draw](shots/draw.png) | ![workshop](shots/workshop.png) |
| ![notes](shots/notes.png) | |

## What's inside

| Folder | What it is |
|---|---|
| `quickshell/overview` | The main shell: the bar with Mochi, the launcher, the music/volume/network/calendar/system panels, the toolbox (fridge notes, piggy calculator, bear oven, computer aquarium, fox studio), the settings workshop, the book of shortcuts, the emoji and wallpaper pickers, clipboard history, the puppy screenshot camera with its paint desk, the chameleon colour picker, the hedgehog desktop menu, the quick-note typewriter, the evening mood check-in, pop-up sounds and OSDs, and the window drip animation |
| `quickshell/wall` | The pixel-room wallpaper. Its light follows the real sun (day, sunset, night, real weather), and it reacts to you: it dims at bedtime, poses for stretch breaks, and the blinds come down in focus mode |
| `quickshell/meter` | Rainmeter-style desk widgets drawn into the room's own pixels (clock, calendar, meters, a sticky note for homework) |
| `quickshell/focus` | Super+Z focus mode: a count-up bunny timer, do-not-disturb, hidden widgets, and rain sounds |
| `quickshell/burrow` | Burrow, the mole's file manager (Super+E). It's also the file picker for other apps |
| `quickshell/cutelock` | The lock screen: a Kirby-room title screen with a bunny. Locking melts the desktop away in pixel columns |
| `quickshell/idle`, `askpass` | Idle handling, and the dragon password card for sudo |
| `hypr` | Hyprland config (Lua, Hyprland 0.57) |
| `bin` | The helper scripts the shells call (`cute-*`, `focus-mode`, `theme-toggle`, `cute-lock`, `burrow`, ...) |
| `cute` | Theme palettes (dark and light "Blush" mode), sounds, and the day/night shaders |
| `systemd`, `kitty` | The user services for the keyboard colour and lyrics romaji, and the terminal config |

## Needs

Arch Linux, Hyprland 0.57+ (Lua config), quickshell 0.3.x, kitty, grim, slurp, wl-clipboard, jq,
python-gobject, pipewire (+ rtkit), ffmpeg/Qt multimedia. Optional: asusctl (keyboard colours),
localsend (send to phone), Spotify, Obsidian (study quests and focus log).

## Setting it up

From the top of the repo, run one command:

```bash
./install.sh --dry-run   # see what it would do first (changes nothing)
./install.sh             # install: packages, files, fonts, Burrow's USB helper, lyrics romaji, services
./install.sh --extras    # also the themed apps: Spotify + spicetify, Zen, Obsidian, LocalSend
```

Anything it replaces is backed up to `~/.local/state/chiezus-rice-backup/<date-time>/` first. It also changes the
paths and username inside the files to yours. The folders go here:

```
quickshell/*  -> ~/.config/quickshell/        fonts/*  -> ~/.local/share/fonts/
hypr/*        -> ~/.config/hypr/
bin/*         -> ~/.local/bin/                share/*  -> ~/.local/share/
cute/*        -> ~/.config/cute/              systemd/* -> ~/.config/systemd/user/
kitty/*       -> ~/.config/kitty/
```

Afterwards, only you can do these:

- download the wallpapers (below)
- for the real sun and weather: `~/.config/cute/place.json` with `{"lat": .., "lon": ..}`
- check `~/.config/hypr/config/monitors.lua` matches your screen
- log out and choose Hyprland (uwsm)

Notes, clipboard history, calendar events and screen time are created as you use the rice.

## Not included (other people's work)

These belong to other artists, so they aren't in the repo. The rice works without them, but looks best with them:

- **Wallpapers.** Put them in `~/Pictures/Wallpapers/`:
  - the pixel room with the girl at her desk (`wallpaper-wallsflow-com.mp4`, from wallsflow)
  - the Kirby room for the lock screen (`kirby-1-wallsflow-com.mp4`, art by Pixel Jeff, from wallsflow)

  The day/night light masks are drawn from the art, so they're left out too.
- **The Pixelon font.** The shells ask for "Pixelon UI", my edited version of Pixelon. Install Pixelon
  and rename its family to "Pixelon UI" (in FontForge, for example). Without it, a normal font is used.
- **The RedLoto2 cursor.** Hyprland falls back to the default cursor; change `XCURSOR_THEME` in
  `hypr/config/env.lua` to any cursor you have.

Included and free to share: Maple Mono NF (SIL Open Font License, see `fonts/MapleMono-NF/LICENSE.txt`),
and all the sounds, pixel art and shaders, which are made for this rice.
