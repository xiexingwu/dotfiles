Version-controlled contents of `~/.config`.

# Layout

The repo has three sources of config:

| Source | Where | On which machines |
|---|---|---|
| **core** | `zsh/`, `nvim/`, `rex/`, `git/`, `aerospace/`, `borders/`, `starship.toml`, `home/`, `scripts/` | every machine |
| **personal** | `personal/` | personal machines only |
| **work** | `work/`: a separate work repo, cloned into `~/.config/work` and ignored here | work machines only |

Layer content reaches an app in one of two ways.

**Hooked**: the app's config can load other files, so core loads whatever each layer
(personal/work) provides for it, and they combine:

| App | Core hook | Layer files |
|---|---|---|
| zsh | `zsh/.zshenv`, `zsh/.zshrc` | `<layer>/zsh/env/*.zsh` (every shell: PATH, exports), `<layer>/zsh/rc/*.zsh` (interactive: aliases, functions, completions) |
| nvim | `nvim/lua/config/layers.lua` | `<layer>/nvim/plugins/*.lua` (lazy.nvim specs), `<layer>/nvim/init.lua`, `<layer>/nvim/lazy-lock.json` (plugin versions; the active layer's is used: work if present, else personal) |
| rex | `rex/init.lua` | `<layer>/rex/init.lua` |
| git | `git/config` (`[include]`) | `<layer>/git/config` (identity, GitHub auth) |
| Homebrew | `Brewfile` (`scripts/bootstrap.sh`) | `<layer>/Brewfile` |

**Linked**: the app reads one file and can't include others, so each layer keeps its
own full copy and `make setup` symlinks it into place. Only one layer's setup runs: work
on work machines, personal everywhere else. Its links replace any left by the other.

| File | Personal copy | Work copy |
|---|---|---|
| `~/.claude/settings.json` | `personal/home/.claude/settings.json` | `work/home/.claude/settings.json` |
| `~/.config/gh/config.yml` | `personal/config/gh/config.yml` | `work/config/gh/config.yml` |
| kanata, linearmouse | `personal/config/<app>/` | (none: personal machines only) |

Core files are linked the same way from `home/` (`~/.zshenv`, `~/.claude/CLAUDE.md`).
`<layer>/home/` mirrors `$HOME` and `<layer>/config/` mirrors `~/.config`.

On work machines, sparse checkout leaves `personal/` out of this checkout.

# Workflow

- Change something shared: commit and push here, then `git pull` on the other machines.
- Change something machine-specific: put it in the layer, not in core. Add a hook to
  core only when an app needs one.
- nvim plugin versions are locked per layer, so `:Lazy update` only changes the
  current layer's `lazy-lock.json`. Run `:Lazy restore` after pulling a lock change.
- Everything in `$HOME` is a symlink into the repo, so edits made there are already in
  the repo. `make check` lists anything that's no longer linked.

# Machine setup

Install the tools the config relies on. The config doesn't install anything itself.
Shell setup skips tools that are missing, but some config breaks without its tool:
git's pager is `delta`, so without it paged git commands print an error.

1. Get git: `xcode-select --install` on macOS. Fedora has it.
2. Clone over HTTPS (SSH isn't set up yet) into `~/.config`, keeping anything already there:
   ```sh
   git clone https://github.com/xiexingwu/dotfiles.git $HOME/.config_tmp
   cp -vrf $HOME/.config_tmp/. $HOME/.config/
   rm -rf $HOME/.config_tmp
   ```
3. On a work machine, clone the work repo into `~/.config/work` now (see its README).
   Its machine setup comes next, in place of steps 4 and 5 where it says so.
4. Install the tools:
   ```sh
   cd ~/.config && make bootstrap
   ```
   - macOS: Homebrew, then `Brewfile` and each layer's `Brewfile`.
   - Fedora: the same tools from `packages-fedora.txt`, via dnf, cargo or COPR (needs sudo).
   - Both: the rustup, uv and zvm toolchains, from their own installers.
   - Then each layer's `bootstrap.sh`, if it has one (e.g. tools for a distro without dnf).
   - Other systems aren't supported. Install the tools in `Brewfile` by hand.
5. Install Rex from its website (manual download).

# Config setup

With the tools in place, link the config:
```sh
cd ~/.config
make setup   # symlink files into $HOME and ~/.config, and run the layer's setup.sh
make check   # optional: list anything that isn't linked
make zk      # optional: link ~/zk-notes to your notes folder
```
An existing symlink in the way is repointed; a real file is moved aside to `<file>.bak`.
Then follow the layer's README for its own steps (SSH on personal machines, GitHub
login on work machines), and open a new terminal: antidote installs the zsh plugins on
first start.

# Shell

zsh reads its config straight from `~/.config/zsh`. The only zsh file in `$HOME` is
`~/.zshenv`, which sets `ZDOTDIR` to that directory.

- `.zshenv`: PATH and environment, read by every zsh including scripts and `zsh -c`
- `.zshrc`: interactive setup; `conf.d/*.zsh` holds aliases and functions
- `.zsh_plugins.txt`: plugins, loaded by antidote (cloned on first start), including the
  Oh My Zsh completion, directory and key-binding libs via `use-omz`. `antidote update` updates them
- `local.zsh`: settings and secrets for one machine only, not tracked

History stays in `~/.zsh_history`; caches go to `~/.cache/zsh`.
