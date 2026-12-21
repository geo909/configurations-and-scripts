User units. Symlink them into `~/.config/systemd/user/`, then `systemctl --user daemon-reload` and enable the ones you want. Intervals and schedules are in the unit files themselves.

- `atop-user.service`: per-process CPU recorder for the CPU spike monitor (main README, i3 section).
- `auto-theme.service` + `auto-theme.timer`: run `bin/auto-theme apply` periodically, light/dark theme following the sun (main README). Enable the timer: `systemctl --user enable --now auto-theme.timer`.
- `please-take-a-break.service`: runs the `ptab` daemon (separate repo `~/git/please-take-a-break`, installed with `uv tool install -e .`). Started from `i3/config`, not enabled (plain i3 never reaches `graphical-session.target`).
- `zplug-update.*`, `zsh-compdump.*`: zsh maintenance timers (main README, ZSH).
