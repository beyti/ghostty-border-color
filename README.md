# ghostty-border-color

Gives each [Ghostty](https://ghostty.org) terminal its own border color, so you can tell them apart at a glance. macOS only, for zsh.

New terminals take the first free color of orange, blue, green, purple, yellow, red and cyan. After that, colors are generated to look as different as possible from those in use. Closing a terminal frees its color.

## Install

Clone it somewhere permanent, because the install points at this folder:

```sh
git clone https://github.com/beyti/ghostty-border-color.git
cd ghostty-border-color
./install.sh
```

Then restart Ghostty. The script links `ghostty-color` into `~/.local/bin`, adds a `config-file` line to your Ghostty config, and adds a short block to `~/.zshrc`. To update, run `git pull`. To uninstall, undo those three things.

## Install with Nix (Home Manager)

Add the flake input:

```nix
inputs.ghostty-border-color.url = "github:beyti/ghostty-border-color";
```

Then, in your Home Manager config:

```nix
imports = [ inputs.ghostty-border-color.homeManagerModules.default ];

programs.ghostty-border-color.enable = true;
programs.ghostty.enable = true;
programs.ghostty.package = null; # if Ghostty is installed outside Nix
programs.zsh.enable = true;
```

`inputs` has to reach your modules, usually through `extraSpecialArgs`. It needs Home Manager 25.05 or newer.

## Use

```sh
ghostty-color next      # another color
ghostty-color pink      # a color by name
ghostty-color '#ff8800' # any color
ghostty-color off       # no border
ghostty-color list      # colors in use
```

To change the automatic colors, edit `AUTO` in `ghostty-color`. The border width is `WIDTH` in `border.glsl`.

## How it works

`border.glsl` is a Ghostty custom shader that draws a border in the color of palette slot 199. `ghostty-color` sets that slot for one terminal with an escape sequence (OSC 4), and tracks the colors in use in `~/.cache/ghostty-color`. Programs that use palette color 199 will show the border color instead.
