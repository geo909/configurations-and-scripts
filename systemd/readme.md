Add the stuff here under ~/.config/systemd/user/....

Units here are symlinked into ~/.config/systemd/user/. `atop-user.service` is documented in the main README (CPU spike monitor).

`auto-theme.service` + `auto-theme.timer` run `bin/auto-theme apply` every 10 minutes (light/dark theme following the sun, see the main README). Enable with `systemctl --user enable --now auto-theme.timer` after symlinking both files.

`please-take-a-break.service` runs the `ptab` daemon (separate repo `~/git/please-take-a-break`, installed with `uv tool install -e .`). Enable with `systemctl --user enable --now please-take-a-break.service` after symlinking.
