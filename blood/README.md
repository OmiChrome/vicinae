# Vicinae in Blood

A port of the Vicinae launcher to [Blood](https://github.com/anomalyco/blood), for KDE Plasma on Wayland. The C++ app is untouched; this one installs beside it as `vicinae-blood` and keeps its own state.

## Build

You need Blood, Clang 19 or newer, a Vulkan driver, `make`, and:

| Distribution | Packages |
| --- | --- |
| Debian, Ubuntu, KDE neon | `libwayland-dev libxcb1-dev libxcb-render0-dev libxcb-shm0-dev libxkbcommon-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev` |
| Fedora | `wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel` |
| Arch | `wayland libxcb libxkbcommon freetype2 harfbuzz fontconfig` |

`ui`, Blood's window library, also needs `wgpu-native` v29:

```sh
curl -fsSLO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.0.0/wgpu-linux-x86_64-release.zip
unzip wgpu-linux-x86_64-release.zip -d wgpu
sudo mkdir -p /usr/local/include/webgpu
sudo cp wgpu/include/webgpu/*.h /usr/local/include/webgpu/
sudo cp wgpu/lib/libwgpu_native.so /usr/local/lib/
```

Then, in this folder:

```sh
make install
systemctl --user daemon-reload
systemctl --user enable --now vicinae-blood
```

To try it without installing, run `make build && ./vicinae server`, and `./vicinae toggle` in another terminal.

`make appimage` packs everything into one file, `vicinae-blood-x86_64.AppImage`, which takes the same commands. It needs `patchelf` and [appimagetool](https://github.com/AppImage/appimagetool), and runs on x86-64 CPUs with AVX2 and distributions with the build machine's glibc or newer.

## Shortcut

In System Settings → Keyboard → Shortcuts, choose Add New → Command, enter `~/.local/bin/vicinae-blood toggle` with its full path, and assign a key. KRunner owns Alt+Space by default, so clear it there first if you want that key.

## At run time

| Program | Used for |
| --- | --- |
| `busctl`, `loginctl` | Power commands and the window list |
| `wl-paste` (wl-clipboard 2.2 or newer) | Clipboard history; without it the history stays empty |
| Noto Color Emoji | Color in the emoji grid; without it emoji are drawn in one color |
| `rsvg-convert` | App icons that use SVG features Blood's `svg` package lacks |

State lives in `~/.local/state/vicinae-blood`. On its first run the port takes the theme and favorites from `~/.config/vicinae/settings.json`, which it never writes. Clipboard history is stored there as plain text, without anything the source marked as sensitive.

## What is ported

Root search with ranking and favorites, applications and their actions, System Settings modules, the calculator and unit conversion, power commands, themes, the emoji and symbol grid, the window switcher, text clipboard history, links, the action panel, and the matching default keys.

Not ported: extensions and the stores, AI, file search, snippets, shortcuts and script commands, currency conversion, images in clipboard history, the settings window, aliases and custom keybindings, translations, window blur, and pasting straight into the focused app. Blood's `ui` has no input-method support under Wayland, so Fcitx and IBus cannot type into it.

## Layout

`src/model.blood` holds all state and behavior and does no I/O. `view.blood` draws it, and `server.blood` owns the window, the socket and the processes. `make check` runs the checks and tests. `tools/gen_glyphs.py` rebuilds `assets/glyphs.tsv` from the C++ tables.
