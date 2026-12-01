Always call me Mr.Twinkle

you must use context7, serena, sequential thinking, graphify

# Nushell config

Personal Nushell config (`$nu.default-config-dir`). `config.nu` sources every
file in `conf.d/` in numeric order (`00-core` → `99-local`).

## Validate changes
- `nu -c 'source config.nu'` — parse the whole config; errors surface here.
- `reload` — exec a fresh `nu` to apply changes (from `conf.d/00-core.nu`).
- `nuconfig` — open config in `$EDITOR`.

## Gotcha: load list is explicit
`config.nu` is an explicit `source` list, NOT a glob. A new `conf.d/NN-x.nu`
won't load until you add a matching `source` line to `config.nu`.

## Completions
- External: **carapace** (`conf.d/20-completions.nu`), alias-aware — expands the
  full alias, so `gco<tab>` completes branch names. Update: `brew upgrade carapace`
  (macOS) / `sudo dnf upgrade carapace-bin` (Fedora) / `scoop update carapace-bin` (Windows).
- Native nu_scripts files in `conf.d/completions/` auto-load via the generated
  `_loader.nu` (never hand-edit it). Manage with `completions-add <tool>`,
  `completions-remove <tool>`, `completions-update`, `completions-reload`.
  Recovery if a stale ref breaks startup: `nu conf.d/completions/_regen.nu`.

## Platforms: macOS + Fedora + Windows
- Same files on all. Branch on `$nu.os-info.name` (`"macos"`/`"linux"`/`"windows"`)
  only where a path really differs (pnpm home, `psqlstart`, `/etc/paths`, `stty`);
  otherwise probe tools with `which` at runtime (`cleanup`, EDITOR/PAGER) — never
  assume brew.
- Use `$nu.home-dir`, never `$env.HOME`: Windows doesn't set HOME.
- `vendor/autoload/` is generated per machine by `vendor-autoload` into
  `$nu.data-dir` (the config dir on macOS and Windows, `~/.local/share/nushell`
  on Linux) and holds host paths — git-ignored, never commit it.
- Windows setup is automated by `install.ps1` (Scoop: nu, tools, `extras`
  bucket for carapace-bin; config in `%APPDATA%\nushell`). Keep it in sync too.
- Fedora setup is automated by `install.sh` (`curl … | bash`, see README):
  nushell >= 0.116 (Fedora's own package is too old, 0.99), dnf tools, starship
  (COPR atim/starship), carapace (`carapace-bin`, yum.fury.io/rsteube), clone,
  plugins, login shell. Keep it in sync when the config gains a tool dependency.

## Plugins
- Core plugins (polars, gstat, formats, query, inc) ship **prebuilt** with
  Homebrew's `nushell`. Register from `/opt/homebrew/bin/nu_plugin_*` — never
  `cargo install` them (fails on a rust nightly toolchain; polars is a huge
  compile). On Fedora the nushell RPM ships them in `/usr/libexec/nushell/`;
  on Windows Scoop's `nu` has them next to nu.exe (`nu_plugin_*.exe`).
  Registered plugins persist and auto-load in new shells; no
  `plugin use` line needed in config.
- Gotcha: `plugin add` stores the resolved Cellar path
  (`.../nushell/<version>/bin/...`), so `brew upgrade nushell` dangles every
  plugin. After upgrading, run `pluginsync` (`conf.d/19-plugins.nu`) then `reload`.
  Same with `scoop update nu`: the `current` junction resolves to `apps/nu/<version>`.

## Conventions
- Prefix external commands with `^` (`alias ls = ^eza`) to bypass builtins.
- Prefer `alias` over `def` for pure passthroughs — carapace completes aliases,
  not custom `def`s. Use `def` only for computed args / logic.
- `source`/`use` are parse-time: paths must be parse-time constants
  (`$nu.default-config-dir | path join ...`).
- The agent/non-interactive shell is POSIX (zsh) or PowerShell on Windows, not
  nu — run Nushell code via `nu -c '...'`. `nu -c` skips config.nu: to test the
  config use `nu --config config.nu --env-config env.nu -c '...'`.
- History is SQLite; `history.sqlite3-wal`/`-shm` are transient (don't commit).
