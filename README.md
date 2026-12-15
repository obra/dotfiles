# dotfiles

Symlink-deployed dotfiles. The `manifest` lists every tracked file (one repo-relative path per line,
optional `macos`/`linux` tag). This is a **content repo** for the `homedir-manager` engine — the
`.homedir-manager.conf` marker opts it in, and the engine symlinks each manifest entry into `$HOME`
at the mirrored path.

## Daily use
Edit files in place — they're symlinks into this repo. Then `git commit`. That's it.
Run `homedir-manager install` only on a new machine or after adding a NEW file to the manifest.

## Commands (from the homedir-manager engine)
- `homedir-manager install --dry-run` — preview actions, change nothing.
- `homedir-manager install` — deploy. Idempotent. Pre-existing files are moved to
  `~/.dotfiles-backup/<timestamp>/`, never overwritten.
- `homedir-manager audit` — scan for leaked secrets, deploy drift, and bad perms.
- `sh test/run.sh` — run this repo's own tests.

## Secrets
Secrets never live in this repo. [fnox](https://fnox.jdx.dev) is the single mechanism: each secret is a
declared entry in `~/.config/fnox/config.toml` (a reference, not a value) and is resolved at runtime by
the tool that needs it. Shell config wraps each tool so it runs under `fnox exec`; for a one-off,
`withsecrets <tool>`. General setup, conventions, and patterns are documented with the engine
(`homedir-manager/share/SECRETS.md`).

## Bootstrap a new machine
**Mac:** run `bin/mac-bootstrap` — one command installs CLT, Homebrew, the repos, symlinks,
Brewfile packages, mise tools, and Claude Code. Full process incl. the interactive-login
checklist: [docs/new-machine.md](docs/new-machine.md).

**Linux / manual:**
1. `git clone https://github.com/obra/dotfiles ~/git/dotfiles` and
   `git clone https://github.com/obra/dotfiles-private ~/git/dotfiles-private`
2. Clone the `homedir-manager` engine into `~/git/homedir-manager` and run `~/git/homedir-manager/bootstrap`.
3. `mkdir -p -m 700 ~/.ssh/s` (the ssh ControlPath dir; `mac-bootstrap` makes it on macOS), then
   `homedir-manager install`
4. Secrets: in the 1Password app, turn on Settings → Developer → "Integrate with 1Password CLI".
   Then log the Bitwarden CLI in with the API key stored in 1Password:
   `BW_CLIENTID="$(op read 'op://automation/bitwarden-cli/client_id')" BW_CLIENTSECRET="$(op read 'op://automation/bitwarden-cli/client_secret')" bw login --apikey`.
   `bw-unlock` and `fnox` handle the rest; check with
   `BW_SESSION="$(bw-unlock)" fnox get OPENROUTER_API_KEY | wc -c` (nonzero means it resolved).
5. `lock-stray-zshrc` — hold the inert root `~/.zshrc` immutable so editors that don't know about
   z4h can't clobber shell config (real config is `~/.config/zsh/.zshrc` via ZDOTDIR). macOS needs
   no privileges; Linux needs `sudo lock-stray-zshrc`. Run `lock-stray-zshrc unlock` to undo.
6. `arq-clear-snapshots` — after pausing Arq, stop its background services, delete only live
   Arq-named APFS snapshots, verify their removal, and restore the services. Use `--yes` to skip
   the interactive confirmation.
