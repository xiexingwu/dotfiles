# Dotfiles (~/.config)

Read README.md first: it describes the core / personal / work layout, and how layers are hooked or linked in.

## Where a change goes

Before editing, decide which layer a change belongs to:

- **core** (top-level folders): useful on every machine, and harmless where its tool
  is missing. Guard tool-specific lines, e.g. `(( $+commands[zoxide] ))` or the
  `(N-/)` glob qualifier in PATH entries.
- **personal** (`personal/`): personal accounts, identities and synced folders,
  personal-only apps, macOS desktop tools.
- **work** (`work/`, a separate repo cloned into this folder and ignored here):
  anything about the employer, its machines (the Mac laptop, the RDE Cloud
  Workstation), its accounts, network or internal tools.

If it isn't clear which layer a change belongs to, ask before editing. Never move work
content into this repo, or personal content into the work repo.

## Rules

- A layer's files take effect in one of two ways (README: hooked vs linked):
  - **Hooked**, when the app's config can load other files: core loads the layer's
    files. If the app has no hook yet, add a small, general one to core (it must do
    nothing when a layer has no files for it), then put the content in the layer.
  - **Linked**, when the app reads a single file: each layer keeps a full copy under
    `<layer>/home/` or `<layer>/config/`, and `make setup` symlinks the right one.
    Prefer hooked where the app allows it, so shared settings aren't duplicated.
- zsh: PATH and exports go in `env/` (read by every shell, must print nothing);
  aliases, functions, completions and anything interactive go in `rc/`.
- Files in `$HOME` are symlinks made by `scripts/link.sh`. Add a new one by putting it
  under `home/` or `<layer>/home/` and running `make setup`; don't copy files into `$HOME`.
- On work machines `personal/` is excluded by sparse checkout; it's still in git.
- Don't commit or push unless asked. Commits to this repo use the personal identity.
- Don't read or move anything under `.ssh/`, or credential files.

## Checking a change

- zsh: `zsh -i -c exit` prints nothing; `zsh -c 'echo $PATH'` for env changes.
- nvim: `nvim --headless +qa` prints no errors.
- links: `make check`.
