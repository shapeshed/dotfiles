#!/bin/sh
# Run from any directory on Arch. Keep the real desktop and tmux server isolated.
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d /tmp/test-theme.XXXXXXXX)
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/.config" GSETTINGS_BACKEND=keyfile
export TMUX_TMPDIR="$tmp" TMUX="$tmp/socket,0,0"
unset TMUX_PANE

# Stop only the test server and remove the disposable checkout.
cleanup() {
  tmux -S "$tmp/socket" kill-server 2>/dev/null || :
  rm -rf -- "$tmp"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

cd "$tmp"
mkdir -p config local/bin .config/helix/themes
cp -R "$repo/config/alacritty" "$repo/config/helix" "$repo/config/tmux" config/
cp "$repo/local/bin/dotfiles" "$repo/local/bin/toggle-theme" local/bin/
toggle="$HOME/.local/bin/toggle-theme"
schema=org.gnome.desktop.interface
palette=.local/state/catppuccin/alacritty.toml
colours=config/alacritty/themes/catppuccin
theme=.config/helix/themes/catppuccin_current.toml

# Alacritty must find its import before the first sync. Helix is unmanaged.
printf 'inherits = "catppuccin_macchiato"\n' > custom.toml
cp custom.toml "$theme"
./local/bin/dotfiles install
cmp "$palette" "$colours/catppuccin-mocha.toml"
gsettings set "$schema" color-scheme prefer-dark
"$toggle" --sync
cmp custom.toml "$theme"
"$toggle"
cmp custom.toml "$theme"
mv .config/helix custom-helix
./local/bin/dotfiles install
cmp "$palette" "$colours/catppuccin-latte.toml"
"$toggle"

tmux -S "$tmp/socket" -f /dev/null new-session -d 'sleep 60'
"$toggle" --sync

# A rejected input must leave every active selection at Mocha.
expect_failure() {
  if "$toggle" 2>error.log; then
    printf 'Unexpected success with %s\n' "$1" >&2
    exit 1
  fi
  test "$(gsettings get "$schema" color-scheme)" = "'prefer-dark'"
  cmp "$palette" "$colours/catppuccin-mocha.toml"
  grep -qx 'inherits = "catppuccin_mocha"' "$theme"
  test "$(tmux show -gqv @flavour)" = mocha
  test "$(tmux show -gqv status-bg)" = '#1e1e2e'
}

latte="$colours/catppuccin-latte.toml"
cp "$latte" good.toml
: > "$latte"
expect_failure 'an empty palette'
printf '[colors.primary\n' > "$latte"
expect_failure 'invalid TOML'
sed 's/#eff1f5/#eff1fg/' good.toml > "$latte"
expect_failure 'an invalid RGB value'
mv good.toml "$latte"
cp config/tmux/catppuccin-latte.conf good.conf
sed 's/#dce0e8/#dce0eg/' good.conf > config/tmux/catppuccin-latte.conf
expect_failure 'an invalid tmux colour'
mv good.conf config/tmux/catppuccin-latte.conf
"$toggle"
test "$(tmux show -gqv @flavour)" = latte
test "$(tmux show -gqv status-bg)" = '#dce0e8'
cmp "$palette" "$latte"
grep -qx 'inherits = "catppuccin_latte"' "$theme"
printf 'Theme checks passed.\n'
