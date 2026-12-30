# Dotfiles

Follows the [XDG Base Directory Specification][1].

## Installation

These files are specific to my needs but if you want to install please read the
dotfiles script before running it.

```sh
git clone git@github.com:shapeshed/dotfiles.git
./local/bin/dotfiles install
```

This symlinks the dotfiles folders and files into your home folder.

## Switching themes

Press `Super+Shift+T` in Sway or run `toggle-theme` to switch between Catppuccin
Mocha and Latte. Sway runs `toggle-theme --sync` at login to apply the saved
desktop preference. In an existing session, run it once before opening a
new Alacritty window, then reload Sway to enable the shortcut.

Alacritty reloads its palette. Vim and Neovim in tmux pick up changes while
you edit. Outside tmux they read the preference at startup. In an open Helix
session, run `:config-reload`. The switcher leaves a separate Helix
installation alone.

Run `./tests/toggle-theme.sh` to check the installer and switcher using a
temporary home directory and an isolated tmux server.

## Making changes

1. Make changes to the dotfiles repo
2. `dotfiles install`
3. Commit
4. Push

## Removing dotfiles

```sh
dotfiles uninstall
```

Note that this removes the dotfiles script from your `$PATH` so if you do this
you will need to install again.

[1]:
  https://specifications.freedesktop.org/basedir-spec/basedir-spec-latest.html
