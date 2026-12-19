# Configurations

## Neovim

1. Symlink the `nvim` directory to `$HOME/.config/nvim`
2. Open nvim and run `:PlugInstall`

You may need to install `python3-pynvim` or a similarly-named package for the deoplete plugin to work.

## Vifm

Symlink the `vifm` directory to `$HOME/.config/vifm`

## i3

1. Symlink `i3` to `$HOME/i3`
2. Symlink `i3status` to `$HOME/i3status`
2. Symlink `i3blocks` to `$HOME/i3blocks`

*Prerequisites:* Install `volume-icon-alsa`, `fbxkb` and any other thing that is being autostarted in the bottom of the config file.

### Session save/restore (i3-restore + Chrome windows per workspace)

Restores layouts, terminals (xfce4-terminal), vim/ssh sessions and browsers after a login or reboot. Pieces:

1. Install [i3-restore](https://github.com/jdholtz/i3-restore) (not part of this repo):
   `git clone https://github.com/jdholtz/i3-restore ~/git/i3-restore && cd ~/git/i3-restore && python3 -m venv .venv && .venv/bin/pip install -r requirements.txt`
   Needs `jq`, `xdotool`, `libanyevent-i3-perl`.
2. Create `~/git/i3-restore/config.json` (not tracked): `terminals` = `Xfce4-terminal`/`xfce4-terminal`, `web_browsers` = `/opt/google/chrome/chrome` and `firefox`. Browsers are matched as a *substring of the real process command*, so `google-chrome` would not match; check with `ps`.
3. `scripts/i3-session` wraps it: `start` (restore once, then save every 10 min; run from i3 `exec`), `save`, `restore`. State goes to `~/.local/share/i3-restore` via `i3_PATH` (default `~/.config/i3` is this repo through the symlink, so don't use it). `$mod+e` then `p` saves now; logout/reboot/shutdown from that menu save first.
4. i3-restore starts the browser once and lets Chrome restore its own windows, so all of them land on one workspace. `scripts/chrome-workspaces` fixes that: `save` records workspace per Chrome window keyed by the active tab's title, `restore` moves the restored windows back (`--dry-run` to preview). Needs Chrome set to "Continue where you left off". Limits: only the workspace is restored (not splits), and windows with identical or changed titles are matched best-effort.

### Keeping the keyboard layout (i3 + xfce, no root)

**Problem:** the layout set with `setxkbmap` (in `~/.xprofile`) is lost when a dock, USB hub or wireless receiver is replugged. X falls back to the system default in `/etc/default/keyboard`, which is plain `us`.

**Best way when both i3 and xfce are installed:** let `xfsettingsd` (package `xfce4-settings`) own the layout. It stores it in xfconf and re-applies it whenever X reports a new keyboard. It needs no root and no custom watcher script.

1. The i3 config already starts it: `exec --no-startup-id xfsettingsd`
2. Run `xfce/keyboard-setup.sh` once (safe to re-run). It stores the layout in xfconf and removes xfce's own Print shortcuts so Print stays with i3/flameshot. Edit the values in the script to taste. The settings end up in `~/.config/xfce4/xfconf/xfce-perchannel-xml/`, which is *not* in this repo, so run the script again on a new machine.

   `xfsettingsd` has no slot for general xkb options (only layout-switch and compose), so the script puts all options, including `caps:swapescape`, in the layout-switch value as one list. Because of that, the "Change layout option" dropdown in `xfce4-keyboard-settings` shows blank. That is expected. Don't touch that dropdown, it overwrites the list.
3. `$mod+Shift+r` (restart i3) also re-runs `~/.xprofile`, as a manual fallback.

Side effects of running `xfsettingsd` under i3 (kept on purpose):
- It shows XFCE's display-switch popup (laptop / mirror / extend) when monitors change.
- It also activates XFCE's default shortcuts that i3 does not bind itself (e.g. `Ctrl+Alt+T`, `Ctrl+Alt+L`, `Alt+F1`-`F3`). i3 keeps the keys it already binds, such as `Print`, `$mod+r`, `$mod+e` and `$mod+p`. Change them in `xfce4-keyboard-settings` > Application Shortcuts.

**Alternative with root:** put the layout in `/etc/default/keyboard` (`XKBLAYOUT="us,gr"`, `XKBOPTIONS="grp:win_space_toggle,grp:alt_shift_toggle,caps:swapescape"`, or `sudo dpkg-reconfigure keyboard-configuration`). That is the system default X falls back to, so nothing else is needed. The `xorg.conf.d` section below is the other system-wide route.

**Tried and rejected:** `gsd-keyboard` (GNOME settings daemon) did not apply the layout outside a GNOME session. A script that watches `xinput` hotplug events would also work, but it duplicates what `xfsettingsd` already does.

## xorg.conf.d

Symlink the contents of `xorg.conf.d` under `/etx/X11/xorg.conf.d/`. You will have to use `sudo`.
This will give you things like system-wide Esc & Tab swap.

## ZSH

Update November 11: a lot of stuff has changed to make things more lean for terminal startup

---

1. `git clone https://github.com/ohmyzsh/ohmyzsh.git ~/git/zsh/ohmyzsh`
2. `git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/git/zsh/zsh-users/zsh-syntax-highlighting`
3. `git clone https://github.com/zsh-users/zsh-autosuggestions.git ~/git/zsh/zsh-users/zsh-autosuggestions`
4. Install `jump` by `yay -S jump` or `snap install jump`
5. Run `~/git/zsh/ohmyzsh/tools/install.sh`
6. Symlink `.zshrc`, `.zprofile` and `.zsh_aliases` under $HOME
7. Symlink the stuff under `configurations-and-scripts/systemd` under `~/.config/systemd/user`
8. Run:
   ```
   systemctl --user enable --now zplug-update.timer
   systemctl --user enable --now zsh-compdump.timer
   ```

I may have missed something so there may be the need for a little experimentation with this one. Also, uncomment the lines for `pyenv` when the time comes. You may have to run `zsh` on the terminal for the configuration to take effect.

Also you need to install `lsb_core` (ubuntu) otherwise when sourcing `.zsh_aliases` there will be an annoying message "no lsb modules are available"

## profile

### .profile_george

Symlink this to ~/.profile_george and add the following to your original .profile: `source .profile_george`

### .windows

Symlink this to `$HOME/applications/configurations`. You need vpn for this to work.

## python

### pyenv

1. Install build dependencies:
   ```
   sudo apt update; sudo apt install build-essential libssl-dev zlib1g-dev \
   libbz2-dev libreadline-dev libsqlite3-dev curl \
   libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
   ```
2. `git clone https://github.com/pyenv/pyenv ~/git/python/pyenv`
3. Symlink `~/git/python/pyenv` to `~/.pyenv`
4. Add the following into `.profile`, if it is not there already.
   ```
   # Pyenv
   export PYENV_ROOT="$HOME/.pyenv"
   command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
   eval "$(pyenv init -)"
   ```

### pyenv-virtualenv

There is a guide [here](https://github.com/pyenv/pyenv-virtualenv). In short:

1. `git clone https://github.com/pyenv/pyenv-virtualenv.git $(pyenv root)/plugins/pyenv-virtualenv`
2. `echo 'eval "$(pyenv virtualenv-init -)"' >> ~/.bashrc`
3. Add the following into your `.zshrc` if they are not there already:
   ```
   eval "$(pyenv virtualenv-init -)"
   export PS1='%F{magenta}[$(pyenv version-name)] '$PS1
   ```

# Scripts

## Bin

1. Symlink the `bin` directory to `$HOME/bin`
2. Add `$HOME/bin` to PATH e.g. by adding the following to `~/.profile`
   ```
   export PATH="$PATH:$HOME/bin"
   ```
