Personal layer of the dotfiles: personal identity, synced folders and macOS desktop
apps. Left out of the checkout on work machines.

| Path | What |
|---|---|
| `config/` | Whole app configs (aerospace, borders, kanata, linearmouse, and gh's `config.yml`), symlinked into `~/.config` by `setup.sh` |
| `home/` | Files symlinked into `$HOME`: SSH config and public keys, the Proton Pass agent, Claude Code settings |
| `nvim/lazy-lock.json` | Plugin versions on personal machines |
| `git/config` | Personal git identity; GitHub over SSH (`https://github.com/` URLs are rewritten to the `github` SSH host) |
| `Brewfile` | macOS desktop apps |

# SSH

Keys live in the password manager; only the `.pub` files are on disk.
`~/.ssh/config` points each host at the agent, and `IdentityFile <key>.pub` +
`IdentitiesOnly yes` picks the matching key from it. Clone with the host alias, not
`github.com`:

| Alias    | Agent       | Key               |
|----------|-------------|-------------------|
| `github` | Proton Pass | `id_personal.pub` |

## Proton Pass
1. `pass-cli login`
2. Start the agent (it also starts on every login, serving the Personal vault at `~/.ssh/proton-pass-agent.sock`):
   ```sh
   launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/me.proton.pass.ssh-agent.plist
   ```
   Logs go to `~/.ssh/proton-pass-agent.log`.

## Verify
```sh
ssh -T github
```

Once SSH works, git uses it for every GitHub remote, including the dotfiles' HTTPS
`origin`: `git/config` rewrites `https://github.com/` to `github:`, and gh clones over
SSH too (`config/gh/config.yml`). Gists stay on HTTPS, authenticated by gh.
