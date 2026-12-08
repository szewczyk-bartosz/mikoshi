# Mikoshi

> *"Wake up, Samurai. We've got a city to burn."*

A complete, themed NixOS desktop you add to your own flake and switch on piece by piece. Turn on Sway and you get a launcher, bar, notifications, lock screen, login screen, terminal, Neovim and file manager, all matching, without copying any of it into your own config.

<p align="center">
  <img src="assets/desktop.png" alt="Sway desktop with waybar" width="49%">
  <img src="assets/launcher.png" alt="Walker launcher" width="49%">
  <img src="assets/terminal.png" alt="Terminal (Ghostty)" width="49%">
  <img src="assets/neovim.png" alt="Neovim dashboard" width="49%">
</p>

## Getting started

Add mikoshi to your flake, list your users, and enable what you want:

```nix
{
  inputs.mikoshi.url = "github:szewczyk-bartosz/mikoshi";

  outputs = {nixpkgs, mikoshi, ...}: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        mikoshi.modules.nixos.default
        ./hardware-configuration.nix
        {
          mikoshi.meta.users = ["samurai"];
          mikoshi.wm.sway.enable = true;
          mikoshi.gaming.enable = true;

          users.users.samurai.isNormalUser = true;
          home-manager.users.samurai.home.stateVersion = "26.05";
          system.stateVersion = "26.05";
        }
      ];
    };
  };
}
```

Importing the module only turns on the basics (NetworkManager, garbage collection, neovim, tmux). `mikoshi.wm.sway.enable` brings the whole desktop with it, and you can switch any part back off, e.g. `mikoshi.waybar.enable = false;` if you'd rather use your own bar.

## What you get

### Desktops across every monitor

With several monitors, a desktop covers all of them. `Alt+1` switches *every* monitor to desktop 1, and `Alt+Shift+1` sends the focused window to desktop 1 on the monitor it's already on. `Alt+Tab` flips between your last two desktops. Unplug a monitor and its windows move to the ones that remain; plug it back in and the layout comes back.

Arrange your monitors with `Alt+Shift+D`. Until you do, a notification at login reminds you.

### Laptop friendly

- Closing the lid turns the laptop screen off when you're docked.
- The screen locks after 5 minutes idle, the display turns off after 10, and it always locks before sleep.
- Fullscreen video, games and playing audio keep the screen awake.

### One theme everywhere

Everything shares the same colours: windows, bar, launcher, notifications, lock screen, login screen, GTK and Qt apps, and the terminal. Switch the whole desktop to light mode with:

```nix
mikoshi.theme.polarity = "light";
```

### Custom palettes

Bring your own colours with `mikoshi.meta.palette`. You only need to define the mode you use (dark or light). If a colour is missing, or the mode you've selected isn't defined, your build fails with an error saying what's missing.

```nix
mikoshi.meta.palette.dark = {
  base = "#1e1e2e";      # window and terminal background
  surface = "#262637";   # bars, headers, sidebars
  overlay = "#313244";   # cards and popovers
  subtle = "#45475a";    # borders, inactive elements
  text = "#cdd6f4";
  muted = "#7f849c";     # secondary text
  accent = "#89b4fa";    # focus, cursor, active elements
  border = "#89b4fa";    # focused window borders
  danger = "#f38ba8";
  warning = "#f9e2af";
  highlight = "#45475a"; # selected text
  terminal.normal = {
    green = "#a6e3a1";
    blue = "#89b4fa";
    cyan = "#94e2d5";
  };
};
```

The terminal's other colours are picked from the ones above (red from `danger`, yellow from `warning`, and so on), and the bright terminal colours match the normal ones. Set any of them under `terminal.normal` or `terminal.bright` to choose your own.

To keep a palette in its own file (with `dark`, `light`, or both):

```nix
mikoshi.meta.palette = import ./my-palette.nix;
```

To give just one part of the desktop a different look, set its own `palette`. Everything else keeps the main one:

```nix
mikoshi.regreet.palette = import ./greeter-palette.nix;
```

This works for `appearance`, `ghostty`, `lock`, `regreet`, `swaync`, `walker`, `waybar` and `wm.sway`. Icons follow `mikoshi.theme.polarity`, so set it to match your palette.

## Options

### On by default

| Option | What it does |
|---|---|
| `mikoshi.meta.users` | Who gets the desktop config. **Required.** |
| `mikoshi.meta.keyboardLayouts` | Keyboard layouts (default `["gb"]`). `Super+Space` cycles them |
| `mikoshi.meta.palette` | Colours for the whole desktop; see [Custom palettes](#custom-palettes) |
| `mikoshi.theme.polarity` | `"dark"` (default) or `"light"` |
| `mikoshi.network.enable` | NetworkManager |
| `mikoshi.nixGarbageCollection.enable` | Weekly cleanup of old generations, plus extra cleanup when disk space runs low |
| `mikoshi.neovim.enable` | Neovim, [below](#neovim) |
| `mikoshi.tmux.enable` | tmux with `C-Space` prefix, vi keys and mouse |

### Desktop

| Option | What it does |
|---|---|
| `mikoshi.wm.sway.enable` | The Sway desktop, with blur, rounded corners, screenshots, wallpaper and on-screen volume/brightness. Turns on everything below. Also: `capsAsCtrl`, `wallpaper` (an image, or `null` for a solid colour) |
| `mikoshi.walker.enable` | App launcher. Type `=` for a calculator, `/` for files, `:` for clipboard history |
| `mikoshi.waybar.enable` | Floating bar with desktops, window title, clock, audio and tray. Also: `battery.enable`, `minDesktops` |
| `mikoshi.swaync.enable` | Notification centre with do-not-disturb, volume, brightness and power buttons |
| `mikoshi.lock.enable` | Lock screen with a blurred background and clock, plus idle locking |
| `mikoshi.regreet.enable` | Themed login screen |
| `mikoshi.appearance.enable` | Matching GTK and Qt apps, icons, cursors and UI font |
| `mikoshi.thunar.enable` | Thunar file manager with thumbnails. "Open Terminal Here" opens ghostty |
| `mikoshi.graphical.enable` | Audio, fonts and the ghostty terminal |
| `mikoshi.bluetooth.enable` | Bluetooth with a tray icon |

### Extras

| Option | What it does |
|---|---|
| `mikoshi.gaming.enable` | Steam, Heroic, gamemode and Proton tools. Allows unfree packages |
| `mikoshi.obs-amd.enable` | OBS Studio with hardware encoding. **AMD GPUs only** |
| `mikoshi.bmd.enable` | `bmd` from [engramware](https://github.com/szewczyk-bartosz/engramware) |

### Defaults you might want to change

Set any of these in your own config and your value wins.

| Option | Default |
|---|---|
| `time.timeZone` | `"Europe/London"` |
| `i18n.defaultLocale` | `"en_US.UTF-8"` |
| `console.font` | `"Lat2-Terminus16"` |

## Keybinds

**Alt** is the main modifier. Tap **Super** on its own to open the launcher.

| Key | Action |
|---|---|
| `Super` (tap) | Launcher |
| `Super+L` | Lock |
| `Alt+Return` | Terminal |
| `Alt+Shift+Q` | Close window |
| `Alt+H/J/K/L` or arrows | Focus left / down / up / right |
| `Alt+Shift+H/J/K/L` or arrows | Move window |
| `Alt+1…9, 0` | Switch every monitor to desktop 1–10 |
| `Alt+Shift+1…9, 0` | Send window to desktop 1–10 |
| `Alt+Tab` | Previous desktop |
| `Alt+F` | Fullscreen |
| `Alt+Shift+Space` / `Alt+Space` | Toggle floating / switch focus between tiled and floating |
| `Alt+S` / `Alt+W` / `Alt+E` | Stacking / tabbed / toggle split |
| `Alt+A` | Focus parent |
| `Alt+R` | Resize mode (`H/J/K/L`, `Esc` to leave) |
| `Alt+Shift+S` / `Print` | Screenshot an area / the whole screen, copied and saved to `~/Pictures/Screenshots` |
| `Alt+Shift+D` | Arrange monitors |
| `Alt+Shift+C` / `Alt+Shift+E` | Reload / exit Sway |
| Volume, brightness, media keys | Work as expected, with an on-screen indicator |

## Neovim

Neovim, set as your editor and aliased to `vi` and `vim`. Leader is **Space**, and a popup shows the available keys as you type. Try it without installing anything: `nix run github:szewczyk-bartosz/mikoshi#neovim`.

It comes with a fuzzy picker for files, text and symbols, [oil](https://github.com/stevearc/oil.nvim) for editing a directory like a buffer, a symbol outline, autocompletion with snippets, git integration (including lazygit in a floating terminal) and a start screen. Language support is included for **Nix, Rust, Python, TypeScript/React, JavaScript and Astro**, plus JSON, YAML, TOML, HTML, CSS and Markdown: highlighting, completion, go-to-definition, lint warnings, type hints inline, and formatting on save.

| Language | Tools |
|---|---|
| Nix | nixd, alejandra, statix, deadnix |
| Rust | rust-analyzer (with clippy) through rustaceanvim, crates.nvim for `Cargo.toml` |
| Python | basedpyright, ruff |
| TypeScript, JavaScript | vtsls, eslint (fixes applied on save), Tailwind CSS, prettier or biome |
| Astro | astro-ls, prettier |
| JSON, YAML, TOML, HTML, CSS | jsonls and yamlls with SchemaStore, taplo, html, cssls, prettier |

Inside a project with a `.envrc`, the editor loads it through direnv, so the project's own language servers, formatters, TypeScript and Python virtualenv are used, with the editor's copies only as a fallback. Prettier only formats on save in projects that use it (a prettier config, or prettier in `node_modules`); `<leader>cf` uses it anywhere. Add `.direnv` to the project's `.gitignore`, or Tailwind will look through everything it links to and take about a minute to start.

It also works as an IDE: a debugger, a test runner with results in the sign column, a problems list, project-wide search and replace, breadcrumbs, TODO comments, changeset and file-history review, code lens (rust-analyzer's Run / Debug above `main` and tests), an undo-history picker, and folding. Moving or renaming a file in oil updates the imports that point at it, and the edited files are left open for you to save with `:wa`. A starting language server shows its progress in a notification.

| Language | Debugger | Tests |
|---|---|---|
| Rust | codelldb; `<leader>dr` lists cargo's binaries and tests to debug | cargo, through rustaceanvim |
| Python | debugpy, running your program with the project's Python (`$VIRTUAL_ENV`, `.venv`, or the devshell's) | pytest, from the project |
| TypeScript, JavaScript | vscode-js-debug: run the current file in node, or attach to a node process | Vitest, from `node_modules` |

For NixOS and home-manager option completion from any directory, point `mikoshi.neovim.nixdFlake` at your own flake. Set `mikoshi.neovim.jkEscape = true` to leave insert mode by typing `jk`.

| Key | Action |
|---|---|
| `s` / `S` | Jump anywhere on screen / to a syntax node |
| `r` / `R` (after an operator) | Act on a far-away spot / syntax node, then jump back |
| `<C-s>` (while searching with `/`) | Turn jump labels on or off |
| `<leader><space>` / `<leader>ff`, `<leader>fr` | Find files, recent files |
| `<leader>,` / `<leader>fb` | Open buffers |
| `<leader>/` / `<leader>sg`, `<leader>sw` | Search in files, search for the word under the cursor |
| `<leader>sh` `sk` `sR` | Help pages / keymaps / resume the last search |
| `<leader>ss` / `<leader>sS` | Symbols in this file / in the whole project |
| `<leader>sd` / `<leader>sD` | Diagnostics in the project / in this file |
| `<leader>sr` | Search and replace across the project (the word under the cursor, or the selection) |
| `<leader>st` / `<leader>sT`, `]t` / `[t` | TODO comments / only TODO, FIX and FIXME; next / previous one |
| `<leader>su` | Undo history |
| `<leader>xx` / `<leader>xX` | Problems list: diagnostics in the project / in this file |
| `<leader>xQ` `xL` `xt` | Quickfix list / location list / TODO comments, in the problems list |
| `-` / `<leader>e` | Edit the current file's directory, in place / in a floating window |
| `<leader>cs`, `<leader>cd` | Symbol outline, diagnostics on this line |
| `<leader>cf` | Format the file, or the selection |
| `<leader>cR` (Rust) | rust-analyzer's code actions |
| `<leader>cc` / `<leader>cC` | Run the code lens on this line / refresh them |
| `<leader>;`, `[;` / `];` | Pick a symbol from the breadcrumbs; start of the current scope / select the next one |
| `]]` / `[[` | Next / previous use of the symbol under the cursor |
| `zc` `zo` `za`, `zM` / `zR` | Close / open / toggle a fold, close / open all |
| `<leader>uf` / `<leader>uF`, `<leader>uh` | Format on save on or off everywhere / in this buffer, inline type hints on or off |
| `<C-/>` / `<leader>ft`, `<leader>gg` | Floating terminal, lazygit |
| `<C-h/j/k/l>` | Move between splits, and between tmux panes |
| `<leader>-` / `<leader>\|`, `<leader>wd` | Split below / right, close window |
| `[b` / `]b`, `<leader>bb`, `<leader>bd` | Previous / next buffer, other buffer, close buffer |
| `gd` `K` `grn` `gra` | Definition / hover / rename / code action |
| `grr` `gri` `grt` `gO` | References / implementations / type definition / symbols |
| `]d` / `[d`, `<C-s>` (insert) | Next / previous diagnostic, signature help |
| `gcc`, `gc` + motion | Comment out |
| `gsa` `gsd` `gsr` | Add / delete / replace surrounding brackets or quotes |
| `<CR>`, `<C-n>` / `<C-p>`, `<C-e>`, `<Tab>` | Completion: accept, next / previous, close, next snippet field |
| `<leader>gs` `gl` `gb` | Git status / log / history of this line |
| `]h` / `[h` | Next / previous change |
| `<leader>ghs` `ghr` `ghu`, `ghS` `ghR` | Stage / reset / unstage a change, stage / reset the whole file |
| `<leader>ghp` `ghb` `ghd` | Preview a change / blame this line / diff the file |
| `]x` / `[x`, `co` `ct` `cb` `c0` | Next / previous merge conflict; ours / theirs / both / none |
| `<leader>gd` / `<leader>gD` | Review uncommitted changes / everything since the default branch |
| `<leader>gf` / `<leader>gF` | History of this file / of the whole repository |
| `<leader>db` / `<leader>dB` | Debug: toggle a breakpoint / set a conditional one |
| `<leader>dc` / `<leader>dC`, `<leader>dl` | Start or continue / run to the cursor, run the last session again |
| `<leader>di` `dO` `do`, `<leader>dt` | Step into / over / out, stop |
| `<leader>de`, `<leader>du`, `<leader>dr` | Evaluate the expression under the cursor or the selection, show or hide the debugger panels, REPL (Rust: pick what to debug) |
| `<leader>tr` / `<leader>tt` / `<leader>tT` | Tests: run the nearest / this file's / every test file |
| `<leader>td`, `<leader>tl`, `<leader>tS` | Debug the nearest test, run the last again, stop |
| `<leader>ts` / `<leader>to` | Show or hide the test summary / output |

On the start screen: `f` find file, `r` recent files, `g` search in files.

## Roadmap

- Clickable desktops in the bar, plus a keyboard-layout indicator
- Fix windows collapsing onto one monitor after resume
- Make the OBS option work on any GPU
- A tidier home directory

## License

[GPL-3.0](LICENSE)
