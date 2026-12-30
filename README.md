# Configurations

## Neovim

1. Symlink the `nvim` directory to `$HOME/.config/nvim`
2. Open nvim and run `:PlugInstall`

You may need to install `python3-pynvim` or a similarly-named package for the deoplete plugin to work.

Colours come from the terminal, so Neovim follows the light/dark theme. Setting `background`, `termguicolors` or a colorscheme (see `nvim/plugin/colours.vim`) can break that.

## Vifm

Symlink the `vifm` directory to `$HOME/.config/vifm`

## VS Code

Symlink `vscode/settings.json` and `vscode/keybindings.json` to `~/.config/Code/User/`. The colour theme follows the system light/dark mode (`window.autoDetectColorScheme`, see "Auto light/dark theme" below); the two themes are `workbench.preferredLightColorTheme` / `preferredDarkColorTheme` in `settings.json`. The dark one comes from the Yaru extension, `adsoncicilioti.yaru-vscode`.

This repo is public, so keep work-specific settings out of these files. Put them in the work project's `.code-workspace` or `.vscode/settings.json` (both gitignored there); e.g. `dbt.allowListFolders` lives in the BI monorepo workspace file.

## Ghostty

Install it (`sudo snap install ghostty --classic`) and symlink the `ghostty` directory to `~/.config/ghostty`. Scripts run `i3-sensible-terminal`, which starts `$TERMINAL` (set in `profile/.profile_george`; log in again after changing it).

Starting the snap takes seconds, so one Ghostty stays running (`quit-after-last-window-closed` in `ghostty/config.ghostty`, autostarted by `i3/config`) and `$mod+Return` asks it for a window over D-Bus. That binding names Ghostty, so change it too when switching terminals.

## herdr

Symlink `herdr/config.toml` to `~/.config/herdr/config.toml` (only that file; the directory also holds logs and session state). Its theme setting makes herdr's own UI use the terminal's colours.

Known limitation: herdr's stable release doesn't tell programs in its panes when the light/dark mode changes ([herdr #4183](https://github.com/herdrdev/herdr/issues/4183)). One that was already running, such as Claude Code, keeps the old colours until you run `/theme` in it or restart it.

## i3

1. Symlink `i3` to `~/.config/i3` (the config and scripts refer to each other through that path)
2. Symlink `i3/i3blocks/config` to `~/.config/i3blocks/config`

`i3status/config` is an old config kept for reference; the bar runs i3blocks.

*Prerequisites:* everything started in the AUTOSTART section of `i3/config`, plus `i3blocks`, `rofi`, `jq`, `xdotool`, the fonts named in the `bar {}` blocks, and whatever the block scripts in `i3/i3blocks/scripts` call.

### Colours (Yaru palette)

i3 window borders, both bars, the i3blocks colours and the conky panel share one palette taken from Yaru-prussiangreen-dark (GTK) and the "Yaru Dark" VS Code theme: dark greys for backgrounds, prussian green as the accent (focused workspace, conky), orange for the focused window border and binding mode, red for urgent. They stay dark in both light and dark mode. The terminal is the exception: the Ghostty themes in `ghostty/themes/` carry the same Yaru colours for dark and light, with ANSI "blue" being prussian green, "yellow" amber and "red" Yaru red/orange. zsh (`zsh/.spaceshiprc.zsh`, syntax highlighting, autosuggestions, `ls`) deliberately uses only ANSI colour names, so it follows the terminal palette and stays readable in both modes. Don't put hex colours in the prompt. The master copy is the `set $y_*` block in the appearance section of `i3/config`; `i3/i3blocks/scripts/colors.sh` (`TEAL` is a lightened prussian green so it reads on the bar) and `i3/conky/desk.conf` repeat the values by hand, so change all three together. After editing, `$mod+Shift+r` reloads i3 and the bar, and `scripts/desk-conky` restarts the conky panel.

### Monitor swap (manual and automatic)

`i3/scripts/swap-sides` ($mod+Shift+p, or click the `⇄` block in the bar) flips the two workspace groups (`GROUP_A`/`GROUP_B` at the top of the script) between the two outer monitors, to vary head position. `i3/scripts/auto-swap-sides` does it automatically: every `$swap_minutes` it shows a notification and swaps `$swap_warn` seconds later (no idle check, it swaps even while you type; one monitor = nothing happens). Both are `set` variables in `i3/config` (`0` minutes turns it off). `exec_always` starts the timer, so `$mod+Shift+r` applies a changed value and replaces the running timer. `swap-sides` reloads i3, so every swap, by key or by timer, restarts the countdown too (a new timer kills any other running one). It is a plain loop started by i3, not cron or systemd, so it needs no `DISPLAY`/i3 socket plumbing and ends with the session. The `[swap]` bar block shows the countdown to the next automatic swap, read from the file named by `NEXT` in `auto-swap-sides` (no countdown when auto swap is off). Test without moving anything: `SWAP_CMD="swap-sides --dry-run" auto-swap-sides 0.3 5`.

Default layout: X's primary monitor carries the full bar and the tray, and the other monitor gets a bar with workspace buttons only. Which group goes on which side is in the pin files, `i3/pins/default.conf` and `i3/pins/swapped.conf` (`workspace N output primary|nonprimary`, so no output names are hardcoded). Set the primary once per monitor setup in XFCE Display settings; xfsettingsd remembers it, and `i3/scripts/ensure-primary` picks one if none is set. The config includes `i3/pins/current.conf`, a gitignored symlink to one of them. A swap moves the existing workspaces, repoints that link and runs `i3-msg reload`, so new workspaces open on their group's current side as well. `ensure-primary` creates the link (default sides) at login if it is missing.

### Workspace names

Workspaces are plain numbers until renamed. A second set sits on the F-keys (`$mod+F1` and up, with the same `Ctrl`/`Shift` variants as the number row): i3 numbers them after the number-row ones, but the bar shows the key (`$wsf*` in `i3/config`), and they are split between the monitor groups like the number row. `$mod+n` (`i3/scripts/rename.sh`) asks for a name through rofi and labels the workspace with its number (or F-key) in bold orange followed by the name; an empty name resets it. The label must start with `N:` so i3 keeps the workspace number (pins and `$mod+N` match on it); the bars hide that prefix with `strip_workspace_numbers`. The label format and colour are in the script, the bar tab colours in the `bar {}` blocks of `i3/config`.

### Slack

Slack is a floating, sticky scratchpad window: `$mod+x` shows or hides it, it follows workspace switches on its monitor, and new messages don't pull it up (the urgent-window rule skips it). It starts with i3; if you quit it, start it again from the launcher (`$mod+d`), since the key only toggles an open window. The size is in the Slack `for_window` rule in `i3/config`. `$mod+minus` still cycles through every scratchpad window, Slack included.

### Dictation (voxtype)

`$mod+;` starts and stops English dictation, `$mod+Shift+;` Greek (`voxtype record toggle`, with `--profile greek`). The binds and the autostart line are at the end of `i3/config`, and the desk conky lists the keys. The `voxtype` binary lives in `~/.local/bin`, outside this repo.

### Auto light/dark theme (follows the sun, like redshift)

`bin/auto-theme` flips the GTK theme and icons between `Yaru-prussiangreen` and `Yaru-prussiangreen-dark`, live, through xfconf (`xfsettingsd` owns the theme, so editing `settings.ini` has no effect) plus the GNOME `color-scheme` (Chrome, GTK4). Ghostty follows that setting itself (`theme` in `ghostty/config.ghostty`), so programs running in it are told about the change. Apps that follow the OS (Ghostty, VS Code, Chrome, Firefox) read it through xdg-desktop-portal. Under i3 no portal backend is selected (the GTK one is registered for GNOME only), so symlink `xdg-desktop-portal/portals.conf` to `~/.config/xdg-desktop-portal/portals.conf` and run `systemctl --user restart xdg-desktop-portal`. VS Code is set up for this in `vscode/settings.json` (see "VS Code" above). It reads the location and `elevation-high` from `redshift/redshift.conf`, so it goes dark when redshift starts fading (earlier than sunset, on purpose) and light again after sunrise, with a little hysteresis (`HYSTERESIS` in the script).

1. Symlink `systemd/auto-theme.{service,timer}` into `~/.config/systemd/user/` and `systemctl --user enable --now auto-theme.timer` (i3 also starts the timer at login). Needs `bin` symlinked to `~/bin` and python3 (stdlib only). Manual state is kept in `~/.local/state/auto-theme.json`.
   To switch another app, add a call in `set_theme()` in `bin/auto-theme`.
2. `$mod+Shift+t` toggles manually. A manual choice lasts until the sun next crosses the threshold, then the schedule resumes. `auto-theme auto` drops it at once, `auto-theme status [--at 2026-12-20T17:30]` shows elevation and state.
3. The i3blocks `[theme]` block (next to redshift) shows the current mode, with an orange `*` for a manual choice. Left click toggles, right click returns to auto.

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

A conky panel for the second monitor that helps find out what caused an occasional CPU spike. The conky shows the live view, and `atop` keeps the history so a spike can be looked up afterwards. `$mod+o` opens it in front of the other windows (it is not part of the i3 layout) and closes it again.

**Dependencies** (need sudo once): `sudo apt install conky-all atop`. Also used, all normally present: `xdotool`, `xrandr`, `python3`, `sed`, `column` (util-linux).

**Setup**

1. `~/.config/i3` must point to this repo's `i3` directory (the scripts and the i3 config use that path).
2. Symlink the recorder unit and enable it (no root needed):
   ```
   ln -s ~/git/configurations-and-scripts/systemd/atop-user.service ~/.config/systemd/user/
   systemctl --user daemon-reload
   systemctl --user enable --now atop-user.service
   ```
3. Reload i3 (`$mod+Shift+c`). `$mod+o` opens the panel; nothing starts it at login.

**Pieces**

- `systemd/atop-user.service`: runs `atop` as a normal user and records to `~/.local/share/atop/atop_YYYYMMDD_HHMM.raw`, one file a day, deleting old files at service start (interval, samples per file and retention are in the unit; see Tuning). It runs niced. The system-wide `atop` service from the package keeps recording separately at its much coarser default (changing that needs root); this unit exists because root is not needed for it.
- `conky/desk.conf`: total CPU graph, per-core bars, the top processes right now (conky lists each pid separately, so a program with several processes shows up several times), the "worst offenders" summary and numbered core bars, a rolling list of top-CPU runs, and a closing orange "Selected i3 bindings" block, a hand-kept cheat-sheet (the bindings themselves live in `i3/config`). Each CPU block has a dim legend saying what its numbers are and which scale they use, from the scripts below.
- `scripts/atop_prc.py`: shared reader for the recording. Sums each sample's CPU per program name over all its processes, as a percentage of the whole machine (so it matches the top "CPU" line). atop only offers per-program grouping as an interactive key, not as parseable output, so this parses `atop -P PRC`.
- `scripts/cpu-offenders [minutes] [top_n] [spike_pct]`: the last N minutes by program (average and peak CPU), and the last sample above `spike_pct` of total CPU.
- `scripts/cpu-5s-samples [minutes] [max_lines]`: the top programs per atop sample, merged by Python: consecutive samples with the same top program become one run line (start time, duration, its CPU range, most frequent second-busiest program), so a steady hog is one line and short spikes by other programs stand out. The sample length comes from the recording. With `--conky` it adds conky colour markup (top program bright, 2nd dimmed), which is why the panel calls it through `${texecpi}`. Its format and `cpu-offenders`' share one character grid so the tables line up; the "Now" block is aligned to it with `${alignr}` in `i3/conky/desk.conf`.
- `scripts/desk-conky`: (re)starts conky on the non-primary monitor, found through `xrandr`, and passes its index in `CONKY_HEAD`.
- `scripts/desk-toggle` (`$mod+o`): starts conky through `desk-conky` and raises it, or stops it if it is open. Conky reads the monitor geometry only at startup, so a panel left running since login ended up misplaced when the layout changed; starting it on demand avoids that. If the layout changes while it is open, close and reopen it. The live CPU graph starts empty on each open; the tables come from the `atop` recording.

**Looking at the history afterwards:** `atop -r ~/.local/share/atop/atop_*.raw`, then `b` to jump to a time, `t`/`T` to step through samples, `p` to group by program, `C` to sort by CPU. Without a log file argument `atop -r` reads the system log in `/var/log/atop`, which only has the coarse system-wide samples.

**Tuning and caveats**

- Interval and disk (measured when the interval was chosen): about 39 KB per sample (466 processes), so 2 s sampling was roughly 3.4 GB a day and 5 s about 1.4 GB a day. To change it, edit the two numbers at the end of `ExecStart` in the unit (interval and samples per file; keep their product at one day) and the `-mtime` value for retention. Samples are averages, so a spike shorter than the interval gets smoothed out. Without root atop has no kernel accounting, so a process that starts and exits within one interval may not appear.
- The panel is an override-redirect window (`own_window_type = 'override'`) which conky puts at the bottom of the stack (`desk-toggle` raises it). Other options were tried and rejected: `dock` and `desktop` windows are still managed by i3 (stretched into a bar / floated over the layout), and `own_window = false` fails because another client owns the root window (`BadAccess`).
- Conky measures `gap_x`/`gap_y` from the content width, not the whole window, so the values in `desk.conf` are larger than the visible margin on purpose.
- The two tables use `${texeci}`/`${texecpi}`, which run in a thread, so the panel opens at once and they fill in shortly after. With `${execi}`/`${execpi}` conky draws nothing until both scripts finish.
- `${texeci}` arguments stop at the first `}` and treat `$` specially, so scripting does not work inside them; that is why the runs list lives in its own script.
- Colours: `own_window_colour`, `own_window_argb_value` and `default_border_color` in `desk.conf`.

### Break tracker (please-take-a-break)

The streak of work without a break lives in its own repo, `~/git/please-take-a-break` (private for now). A user daemon watches X idle time; long enough without input counts as a break. Only glue lives here: `i3/i3blocks/scripts/streak.sh` (the `[streak]` bar block; right click mutes sounds until the next break) and `systemd/please-take-a-break.service`. The break threshold, emoji ladder and notification texts are in `~/.config/please-take-a-break/config.toml`, not tracked anywhere.

1. `cd ~/git/please-take-a-break && uv tool install -e . && ptab init`
2. Symlink `systemd/please-take-a-break.service` into `~/.config/systemd/user/`. `i3/config` starts it at login (plain i3 never reaches `graphical-session.target`, so `enable` alone does nothing); to start it now, `systemctl --user start please-take-a-break.service`
3. `$mod+Shift+r` to pick up the bar block. After editing the config, `systemctl --user restart please-take-a-break`.

## xorg.conf.d

Symlink the contents of `xorg.conf.d` under `/etc/X11/xorg.conf.d/`. You will have to use `sudo`.
This will give you things like system-wide Esc & Tab swap.

## ZSH

1. `git clone https://github.com/ohmyzsh/ohmyzsh.git ~/git/zsh/ohmyzsh`
2. `git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/git/zsh/zsh-users/zsh-syntax-highlighting`
3. `git clone https://github.com/zsh-users/zsh-autosuggestions.git ~/git/zsh/zsh-users/zsh-autosuggestions`
4. Install `jump` by `yay -S jump` or `snap install jump`
5. Run `~/git/zsh/ohmyzsh/tools/install.sh`
6. Symlink `.zshrc`, `.zprofile`, `.zsh_aliases`, `.spaceshiprc.zsh` (prompt) and `profile/.xprofile` (keyboard layout, i3 primary output) under $HOME
7. Symlink the units under `systemd/` into `~/.config/systemd/user` (see `systemd/readme.md` for what each one is; the non-zsh ones are enabled separately)
8. Run:
   ```
   systemctl --user enable --now zplug-update.timer
   ```

I may have missed something so there may be the need for a little experimentation with this one. Also, uncomment the lines for `pyenv` when the time comes. You may have to run `zsh` on the terminal for the configuration to take effect.

Also you need to install `lsb_core` (ubuntu) otherwise when sourcing `.zsh_aliases` there will be an annoying message "no lsb modules are available"

## profile

### .profile_george

Symlink this to ~/.profile_george and add the following to your original .profile: `source .profile_george`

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
