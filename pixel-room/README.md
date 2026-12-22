# ₊˚⊹ pinxie ⊹˚₊

my pink pixel desktop on arch + hyprland <3

i wanted my laptop to feel like a little room, so i made almost every part myself in
[quickshell](https://quickshell.outfoxxed.me/). there's a bear that bakes your timers, a piggy calculator,
a fox that paints, a mole that looks after your files, and mochi the capybara lives in the bar (naps
when you're away and panics when the battery's low)

![desktop](shots/desktop.png)

## peek inside ♡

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

## what's what

- `quickshell/overview`: the main thing! the bar, the launcher (super d), the panels on super b / n / m / s / v,
  the toolbox (notes fridge, piggy calculator, bear oven, computer aquarium, fox studio), the workshop
  for settings (super ,), the book of shortcuts, emoji + wallpaper pickers, clipboard history, the puppy
  screenshot camera with its paint desk, the chameleon colour picker, the quick note typewriter, a little
  mood check-in at night with kitty mochis (super shift e, it has a pixel calendar of your month + your
  days written out), and the drip when you close a window
- showcase mode (super r): for recording! my notes, clipboard, calendar and letters swap to make-believe
  cute stuff and the keys i press show up as little keycaps at the bottom. it turns on by itself while obs
  records :3 the fake stuff lives in `cute/showcase.json`, change it however you like
- `quickshell/wall`: the room wallpaper. the light follows the real sun and weather (yes it rains in
  there), it gets dim at bedtime, she stretches when you've been on the laptop too long, and the blinds
  come down in focus mode
- `quickshell/meter`: tiny widgets drawn right into the room (clock, calendar, pc stats, a sticky note)
- `quickshell/focus`: super z focus mode. a bunny timer in the bar, do not disturb on, widgets hide,
  and rain sounds if you want them
- `quickshell/burrow`: burrow, the mole's file manager (super e). it's the file picker for other apps too
- `quickshell/cutelock`: the lock screen, a kirby room title screen with a bunny. the desktop melts away
  in pixel columns when you lock hehe
- `cute-keys`: the helper that shows your keys in showcase mode. it's extra and it reads your keyboard, so
  it needs `sudo cute-keys/install.sh` (it only listens while showcase mode is on, and hides on password boxes)
- `plymouth`: the boot splash! a little bunny hops while it wakes up, says brb when you restart, and falls
  asleep with "good night..." when you shut down. it's extra, run `sudo plymouth/install.sh` if you want it
  (it adds plymouth + `quiet splash` to grub)
- `quickshell/idle`, `askpass`: idle stuff, and a little dragon that asks for your sudo password
- `hypr`: hyprland config (lua, hyprland 0.57)
- `bin`: the scripts everything calls (`cute-*`, `focus-mode`, `theme-toggle`, `cute-lock`, `burrow`, ...)
- `cute`: colours (dark + a strawberry milk light mode), sounds, and the day/night shaders
- `systemd`, `kitty`: services for the keyboard colour and lyrics romaji, and the terminal

## you need

arch, hyprland 0.57+ (the lua config one), quickshell 0.3.x, kitty, grim, slurp, wl-clipboard, jq,
python-gobject, pipewire (+ rtkit), ffmpeg / qt multimedia

optional: asusctl (keyboard colours), localsend (send stuff to your phone), spotify, obsidian (study
quests + focus log)

## install

from the top of the repo:

```bash
./install.sh --dry-run   # peek first, it doesn't change anything
./install.sh             # packages, files, fonts, burrow's usb helper, lyrics romaji, services
./install.sh --extras    # + the themed apps: spotify w/ spicetify, zen, obsidian, localsend
```

anything it replaces gets backed up to `~/.local/state/pinxie-backup/<date-time>/` first, and it
swaps my username and paths in the files for yours. where everything goes:

```
quickshell/*  -> ~/.config/quickshell/        fonts/*  -> ~/.local/share/fonts/
hypr/*        -> ~/.config/hypr/
bin/*         -> ~/.local/bin/                share/*  -> ~/.local/share/
cute/*        -> ~/.config/cute/              systemd/* -> ~/.config/systemd/user/
kitty/*       -> ~/.config/kitty/
```

then it's your turn:

- grab the wallpapers (below)
- want the real sun + weather? make `~/.config/cute/place.json` with `{"lat": .., "lon": ..}`
- check `~/.config/hypr/config/monitors.lua` fits your screen
- log out and pick hyprland (uwsm)

notes, clipboard, calendar and screen time fill up on their own as you use it

## not in here (other people's art)

these aren't mine so i didn't upload them. it still works without them, it just looks way better with them :3

- **wallpapers**, put them in `~/Pictures/Wallpapers/`:
  - the pixel room with the girl at her desk (`wallpaper-wallsflow-com.mp4`, from wallsflow)
  - the kirby room for the lock screen (`kirby-1-wallsflow-com.mp4`, art by pixel jeff, from wallsflow)
  - the day/night light masks are traced from the art, so they're not in here either
- **pixelon font**: the shells want "Pixelon UI", which is my edited pixelon. install pixelon and rename
  its family to "Pixelon UI" (fontforge works). without it you just get a normal font
- **redloto2 cursor**: hyprland uses the default one instead. change `XCURSOR_THEME` in
  `hypr/config/env.lua` to any cursor you have

included and free to share: maple mono nf (sil open font license, see `fonts/MapleMono-NF/LICENSE.txt`),
plus all the sounds, pixel art and shaders, i made those for this rice

---

thanks for looking!! if you use any of it, show me <3
