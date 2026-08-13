# tmux-config

Personal tmux setup: keeps sessions alive across flaky SSH connections, adds
working mouse scroll/selection, and copies to your local clipboard even over
SSH into a headless box.

## Install / update

One line, on any machine:

```sh
curl -fsSL https://raw.githubusercontent.com/WilliamYKZ/tmux-config/main/install.sh | bash
```

This backs up any existing `~/.tmux.conf`, downloads the new one, and
reloads it if a tmux server is already running.

Prefer not to pipe a script into bash? Just grab the file directly:

```sh
curl -o ~/.tmux.conf https://raw.githubusercontent.com/WilliamYKZ/tmux-config/main/.tmux.conf
```

Then, inside any running tmux session, reload without restarting:
`prefix + r` (or run `tmux source-file ~/.tmux.conf` from outside tmux).

## Why tmux fixes the SSH-drop problem

The tmux *server* runs on the remote machine, independent of your SSH
connection. When your connection drops, the session keeps running — nothing
you were doing is lost. You just reconnect and reattach:

```sh
ssh your-server
tmux new -s work        # first time: start a named session
# ...connection drops, you reconnect...
ssh your-server
tmux attach -t work     # or: tmux a
```

Useful commands:

| Command | Effect |
|---|---|
| `tmux new -s <name>` | start a new named session |
| `tmux ls` | list sessions running on the server |
| `tmux attach -t <name>` (or `tmux a`) | reattach to a session |
| `prefix + d` | detach on purpose (session keeps running) |

`prefix` is `Ctrl-b` by default — not changed here.

If you also want the SSH connection itself to feel less fragile (auto-roams
across network/IP changes instead of freezing on a wifi hiccup), look at
[mosh](https://mosh.org/) — often paired with tmux, but a separate tool.

## What this config does

- **Mouse mode** (`mouse on`) — scroll wheel scrolls back through output,
  clicking switches panes/resizes borders, click-drag selects text.
- **50,000-line scrollback** (tmux's default is 2,000 — too small to
  actually scroll through).
- **vi-style copy mode** — `prefix + [` enters copy mode, `v` starts a
  selection, `y` yanks it. Arrow keys always work regardless.
- **Clipboard integration** — selections (mouse-drag or `y`) are pushed to
  your local clipboard via OSC52, so `cmd+v`/`ctrl+v` outside tmux pastes
  it. Works even over SSH into a box with no `pbcopy`/`xclip` installed.
- **`prefix + r`** — reload the config live, no need to kill the session.
- **`escape-time 10`** — kills the ~500ms lag after pressing Esc that
  otherwise makes vim/nvim feel laggy.

## Clipboard caveats

OSC52 needs your *local* terminal emulator to support it:

| Terminal | OSC52 support |
|---|---|
| iTerm2 | Yes |
| WezTerm | Yes |
| kitty | Yes |
| Windows Terminal | Yes |
| Alacritty | Yes |
| macOS Terminal.app | **No** |

If clipboard sync doesn't work, you're probably on Terminal.app — switch to
iTerm2, or fall back to native selection: most terminal emulators let you
hold a modifier key (often `Option` or `Shift`) while click-dragging to
bypass tmux and select text the normal OS way.

Even without OSC52, copy/paste *inside* tmux always works: `y` or a
drag-release copies into tmux's own buffer, `prefix + ]` pastes it anywhere
in the session, including across panes and windows.

## Optional: auto-attach on SSH login

Not included by default since it's a shell change, not a tmux one — but if
you want every SSH login to drop you straight into a shared session instead
of typing `tmux attach` each time, add this to the **remote** machine's
`~/.bashrc` or `~/.zshrc`:

```sh
if [[ -z "$TMUX" && -n "$SSH_TTY" && $- == *i* ]]; then
  tmux attach -t main || tmux new -s main
fi
```

The `$- == *i*` check keeps this from firing on non-interactive SSH commands
(`scp`, `rsync`, `ssh host cmd`), which would otherwise break.

## Requirements

tmux >= 2.6 (ideally >= 3.2) for reliable clipboard integration; mouse mode
works on any tmux >= 2.1. Check your version with `tmux -V`.
