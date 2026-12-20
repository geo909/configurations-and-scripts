# Configurations

## Neovim

1. Symlink the `nvim` directory to `$HOME/.config/nvim`
2. Open nvim and run `:PlugInstall`

You may need to install `python3-pynvim` or a similarly-named package for the deoplete plugin to work.

## Vifm

Symlink the `vifm` directory to `$HOME/.config/vifm`

## VS Code

Symlink `vscode/settings.json` and `vscode/keybindings.json` to `~/.config/Code/User/`. The theme follows the system light/dark mode (`window.autoDetectColorScheme`, see "Auto light/dark theme" below: Light Modern by day, Yaru Dark at night; the Yaru extension is `adsoncicilioti.yaru-vscode`) and the font is Ubuntu Mono Regular.

This repo is public, so keep work-specific settings out of these files. Put them in the work project's `.code-workspace` or `.vscode/settings.json` (both gitignored there); e.g. `dbt.allowListFolders` lives in the BI monorepo workspace file.

## i3

1. Symlink `i3` to `$HOME/i3`
2. Symlink `i3status` to `$HOME/i3status`
2. Symlink `i3blocks` to `$HOME/i3blocks`

*Prerequisites:* Install `volume-icon-alsa`, `fbxkb` and any other thing that is being autostarted in the bottom of the config file.

### Colours (Yaru palette)

i3 window borders, both bars, the i3blocks colours and the conky panel share one palette taken from Yaru-prussiangreen-dark (GTK) and the "Yaru Dark" VS Code theme: backgrounds `#222222`/`#2c2c2c`, accent prussian green `#308280` (focused workspace, conky), orange `#df4a16` (focused window border, binding mode), red `#c7162b` (urgent). They stay dark in both light and dark mode. The terminal is the exception: the `builtin` xfce4-terminal palettes in `bin/auto-theme` (`TERMINAL`) carry the same Yaru colours for dark and light, with ANSI "blue" being prussian green (`#308280` on light, lightened on dark), "yellow" amber and "red" Yaru red/orange. zsh (`zsh/.spaceshiprc.zsh`, syntax highlighting, autosuggestions, `ls`) deliberately uses only ANSI colour names, so it follows the terminal palette and stays readable in both modes. Don't put hex colours in the prompt. The values live in the `set $y_*` variables at the top of the appearance section of `i3/config`, in `i3/i3blocks/scripts/colors.sh` (`TEAL` is a lightened prussian green so it reads on the bar) and in `i3/conky/cpu.conf`; change them together. After editing, `$mod+Shift+r` reloads i3 and the bar, and `scripts/cpu-conky` restarts the conky panel.

### Monitor swap (manual and automatic)

`i3/scripts/swap-sides` ($mod+Shift+p, or click the circles in the bar) flips workspaces 1-6 and 7-10 between the two outer monitors, to vary head position. `i3/scripts/auto-swap-sides` does it automatically: every `$swap_minutes` it shows a notification and swaps `$swap_warn` seconds later (no idle check, it swaps even while you type; one monitor = nothing happens). Both are `set` variables in `i3/config` (default 20 minutes, 10 seconds; `0` minutes turns it off). `exec_always` starts the timer, so `$mod+Shift+r` applies a changed value and replaces the running timer. `swap-sides` reloads i3, so every swap, by key or by timer, restarts the countdown too (a new timer kills any other running one). It is a plain loop started by i3, not cron or systemd, so it needs no `DISPLAY`/i3 socket plumbing and ends with the session. Test without moving anything: `SWAP_CMD="swap-sides --dry-run" auto-swap-sides 0.3 5`.

Default layout: the RIGHT monitor is X's primary and carries the full bar, the tray and workspaces 7-10; 1-6 go on the other one (`workspace N output primary|nonprimary`, so no output names are hardcoded). Set the primary once per monitor setup in XFCE Display settings; xfsettingsd remembers it, and `i3/scripts/ensure-primary` picks the rightmost monitor if none is set. The pins live in `i3/pins/default.conf` and `i3/pins/swapped.conf`; the config includes `i3/pins/current.conf`, a gitignored symlink to one of them. A swap moves the existing workspaces, repoints that link and runs `i3-msg reload` (which does not re-run `exec_always`), so new workspaces open on their group's current side as well. `ensure-primary` creates the link (default sides) at login if it is missing.

### Session save/restore (i3-restore + Chrome windows per workspace)

Restores layouts, terminals (xfce4-terminal), vim/ssh sessions and browsers after a login or reboot. Pieces:

1. Install [i3-restore](https://github.com/jdholtz/i3-restore) (not part of this repo):
   `git clone https://github.com/jdholtz/i3-restore ~/git/i3-restore && cd ~/git/i3-restore && python3 -m venv .venv && .venv/bin/pip install -r requirements.txt`
   Needs `jq`, `xdotool`, `libanyevent-i3-perl`.
2. Create `~/git/i3-restore/config.json` (not tracked): `terminals` = `Xfce4-terminal`/`xfce4-terminal`, `web_browsers` = `/opt/google/chrome/chrome` and `firefox`. Browsers are matched as a *substring of the real process command*, so `google-chrome` would not match; check with `ps`.
3. `scripts/i3-session` wraps it: `start` (restore once, then save every 10 min; run from i3 `exec`), `save`, `restore`. State goes to `~/.local/share/i3-restore` via `i3_PATH` (default `~/.config/i3` is this repo through the symlink, so don't use it). `$mod+e` then `p` saves now; logout/reboot/shutdown from that menu save first.
4. i3-restore starts the browser once and lets Chrome restore its own windows, so all of them land on one workspace. `scripts/chrome-workspaces` fixes that: `save` records workspace per Chrome window keyed by the active tab's title, `restore` moves the restored windows back (`--dry-run` to preview). Needs Chrome set to "Continue where you left off". Limits: only the workspace is restored (not splits), and windows with identical or changed titles are matched best-effort.

### Auto light/dark theme (follows the sun, like redshift)

`bin/auto-theme` flips the GTK theme and icons between `Yaru-prussiangreen` and `Yaru-prussiangreen-dark`, live, through xfconf (`xfsettingsd` owns the theme, so editing `settings.ini` has no effect) plus the GNOME `color-scheme` (Chrome, GTK4). xfce4-terminal is recoloured through its xfconf keys (open windows update live). Choose the scheme per mode in `auto-theme/auto-theme.conf` (`[terminal] light = ... / dark = ...`): any xfce4-terminal scheme name (`auto-theme list` shows them, e.g. `solarized-light` / `solarized-dark`, also from `~/.local/share/xfce4/terminal/colorschemes`) or `builtin` (default: the original colours for dark, Tango with darkened bright slots for light, defined in `TERMINAL` in `bin/auto-theme`). An unknown name falls back to `builtin` with a warning. Apps that follow the OS (VS Code, Chrome, Firefox) read it through xdg-desktop-portal. Under i3 no portal backend is selected (the GTK one is registered for GNOME only), so symlink `xdg-desktop-portal/portals.conf` to `~/.config/xdg-desktop-portal/portals.conf` and run `systemctl --user restart xdg-desktop-portal`. For VS Code set `window.autoDetectColorScheme: true` plus `workbench.preferredDarkColorTheme` / `preferredLightColorTheme` (`Dark Modern` / `Light Modern`); it is not tracked in this repo. It reads the location and `elevation-high` from `redshift/redshift.conf`, so it goes dark when redshift starts fading (earlier than sunset, on purpose) and light again after sunrise, with 2 degrees of hysteresis.

1. Symlink `systemd/auto-theme.{service,timer}` into `~/.config/systemd/user/` and `systemctl --user enable --now auto-theme.timer` (i3 also starts the timer at login). Needs `bin` symlinked to `~/bin` and python3 (stdlib only). Manual state is kept in `~/.local/state/auto-theme.json`.
   To switch another app, add a call in `set_theme()` in `bin/auto-theme`.
2. `$mod+Shift+t` toggles manually. A manual choice lasts until the sun next crosses the threshold, then the schedule resumes. `auto-theme auto` drops it at once, `auto-theme status [--at 2026-12-20T17:30]` shows elevation and state.
3. The i3blocks `[theme]` block (next to redshift, signal 11) shows `◐ light` / `◑ dark`, with an orange `*` for a manual choice. Left click toggles, right click returns to auto.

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

### CPU spike monitor (conky + atop)

A conky panel for the second monitor that helps find out what caused an occasional CPU spike. The conky shows the live view, and `atop` keeps the history so a spike can be looked up afterwards. The panel sits behind all windows (it is not part of the i3 layout), and `$mod+o` raises/lowers it on demand.

**Dependencies** (need sudo once): `sudo apt install conky-all atop`. Also used, all normally present: `xdotool`, `xrandr`, `python3`, `sed`, `column` (util-linux).

**Setup**

1. `~/.config/i3` must point to this repo's `i3` directory (the scripts and the i3 config use that path).
2. Symlink the recorder unit and enable it (no root needed):
   ```
   ln -s ~/git/configurations-and-scripts/systemd/atop-user.service ~/.config/systemd/user/
   systemctl --user daemon-reload
   systemctl --user enable --now atop-user.service
   ```
3. Reload i3 (`$mod+Shift+c`). The config starts conky at login via `scripts/cpu-conky`. Run it by hand if the panel is ever missing.

**Pieces**

- `systemd/atop-user.service`: runs `atop` as a normal user and records one sample every 5 s to `~/.local/share/atop/atop_YYYYMMDD_HHMM.raw`. Each file covers 24 h, and files older than 3 days are deleted at service start. It runs at `Nice=10`. The system-wide `atop` service from the package keeps recording separately at its 10-minute default (changing that needs root); this unit exists because root is not needed for it.
- `conky/cpu.conf`: total CPU graph, per-core bars, the top 5 processes right now (conky lists each pid separately, so a program with several processes shows up several times), "Worst offenders, last 10 min" and a rolling "Top CPU per 5s sample" list.
- `scripts/cpu-offenders [minutes] [top_n] [spike_pct]`: groups the last N minutes of the atop recording by process name (average and peak CPU) and reports the last sample above `spike_pct` of total capacity. atop only offers per-program grouping as an interactive key, not as parseable output, so this parses `atop -P PRC`. The "Top CPU per 5s sample" list is a plain `atopsar -c -O` pipeline in `cpu.conf`.
- `scripts/cpu-conky`: (re)starts conky on the non-primary monitor, found through `xrandr`, and passes its index in `CONKY_HEAD`.
- `scripts/cpu-toggle` (`$mod+o`): raises the panel above all windows, or lowers it again. The state is read from the X stacking order, so it stays correct after a conky restart. It uses libX11 through `ctypes` because `xdotool` can raise but not lower a window.

**Looking at the history afterwards:** `atop -r ~/.local/share/atop/atop_*.raw`, then `b` to jump to a time, `t`/`T` to step through samples, `p` to group by program, `C` to sort by CPU. Without a log file argument `atop -r` reads the system log in `/var/log/atop`, which only has the 10-minute samples.

**Tuning and caveats**

- Interval and disk: about 39 KB per sample (466 processes), so 2 s sampling was roughly 3.4 GB a day. 5 s is about 1.4 GB a day, about 4 GB with the 3-day retention. Edit `5 17280` in the unit file (interval and samples per file; keep samples times interval at 24 h) and `-mtime +3` for the retention. Samples are averages, so a spike shorter than the interval gets smoothed out. Without root atop has no kernel accounting, so a process that starts and exits within one interval may not appear.
- The panel is an override-redirect window (`own_window_type = 'override'`) lowered to the bottom of the stack. Other options were tried and rejected: `dock` and `desktop` windows are still managed by i3 (stretched into a bar / floated over the layout), and `own_window = false` fails because another client owns the root window (`BadAccess`).
- Conky measures `gap_x`/`gap_y` from the content width, not the whole window, so the values in `cpu.conf` are larger than the visible margin on purpose.
- `${execi}` arguments stop at the first `}` and treat `$` specially, so `awk` programs do not work inside them; that is why the per-sample list is formatted with `sed` and `column -t`.
- Colours: `own_window_colour`, `own_window_argb_value` and `default_border_color` in `cpu.conf`.

### Break tracker (please-take-a-break)

The streak of work without a break lives in its own repo, `~/git/please-take-a-break` (private for now). A user daemon watches X idle time; 5 minutes without input is a break. Only glue lives here: `i3/i3blocks/scripts/streak.sh` (the `[streak]` bar block, signal 10, left click snoozes notifications for 30 minutes) and `systemd/please-take-a-break.service`. The emoji ladder, thresholds and notification texts are in `~/.config/please-take-a-break/config.toml`, not tracked anywhere.

1. `cd ~/git/please-take-a-break && uv tool install -e . && ptab init`
2. Symlink `systemd/please-take-a-break.service` into `~/.config/systemd/user/` and `systemctl --user enable --now please-take-a-break.service`
3. `$mod+Shift+r` to pick up the bar block. After editing the config, `systemctl --user restart please-take-a-break`.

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
6. Symlink `.zshrc`, `.zprofile`, `.zsh_aliases`, `.spaceshiprc.zsh` (prompt) and `profile/.xprofile` (keyboard layout, i3 primary output) under $HOME
7. Symlink the stuff under `configurations-and-scripts/systemd` under `~/.config/systemd/user` (this also includes `atop-user.service`, see the CPU spike monitor under i3; enable it separately)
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
