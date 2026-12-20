# Notes for working in this repo

Personal dotfiles and scripts, symlinked into `$HOME` (see README.md). The repo is public: keep work-specific and machine-specific details out of tracked files.

## Comments and docs

- Give each value one home, and have every other mention point to it instead of copying it. Comments explain why something is done and where the setting lives. Interval lengths, signal numbers, which workspace group goes on which monitor, hex colours and similar values belong where they are defined.
- A value can go in a comment only when it is defined on the same line or right next to the comment, such as a docstring that sits above the code it describes.
- No "last updated" dates or changelogs in files; git has that history.
- README.md documents setup and intent: name the setting and its file (`set $swap_minutes` in `i3/config`), not its current value. Measured figures that explain a past decision are fine if they are labelled as such.
- When you change a feature, update its README section and any comment that describes it, in the same commit. `grep` for the old names or values before committing.
- `systemd/readme.md` lists each unit in one line; add new units there.
