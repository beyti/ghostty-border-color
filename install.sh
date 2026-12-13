#!/bin/sh
# Install for the current user on macOS. Safe to run again.
set -eu
dir=$(cd "$(dirname "$0")" && pwd -P)
[ "$(uname)" = Darwin ] || { echo "Only macOS is supported." >&2; exit 1; }

# Append text to a file, first ending an unfinished last line.
append() {
  if [ -s "$1" ] && [ -n "$(tail -c 1 "$1")" ]; then echo >> "$1"; fi
  printf '%s\n' "$2" >> "$1"
}

# Command
link=$HOME/.local/bin/ghostty-color
if [ -e "$link" ] && [ ! -L "$link" ]; then
  echo "$link exists and is not a link; move it away first." >&2; exit 1
fi
mkdir -p "$HOME/.local/bin"
ln -sfn "$dir/ghostty-color" "$link"
echo "linked   $link"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "note     $HOME/.local/bin is not on your PATH" ;;
esac

# Ghostty config: the first file that exists, else a new one
support="$HOME/Library/Application Support/com.mitchellh.ghostty"
xdg=${XDG_CONFIG_HOME:-$HOME/.config}/ghostty
conf=
for f in "$support/config.ghostty" "$support/config" "$xdg/config.ghostty" "$xdg/config"; do
  if [ -f "$f" ]; then conf=$f; break; fi
done
[ -n "$conf" ] || { conf=$support/config.ghostty; mkdir -p "$support"; }
line="config-file = $dir/ghostty.conf"
if [ -f "$conf" ] && grep -Fqx "$line" "$conf"; then
  echo "ok       $conf"
else
  append "$conf" "$line"
  echo "updated  $conf"
fi

# zsh hook
rc=${ZDOTDIR:-$HOME}/.zshrc
if [ -f "$rc" ] && grep -q 'ghostty-color"* auto' "$rc"; then
  echo "ok       $rc"
else
  append "$rc" "
# Give each Ghostty terminal its own border color
if [[ \$TERM_PROGRAM == ghostty && -o interactive && -t 1 ]]; then
  \"\$HOME/.local/bin/ghostty-color\" auto 2>/dev/null
fi"
  echo "updated  $rc"
fi
echo "Done. Restart Ghostty, or reload its config with Cmd+Shift+, and open a new terminal."
