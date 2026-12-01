# nushell-config

My [Nushell](https://www.nushell.sh) config: modular `conf.d/` layout, carapace
completions, starship prompt, zoxide, atuin, direnv, fzf, git/docker/yarn aliases.
Works on macOS (Homebrew), Fedora and Windows (Scoop).

## Install on Fedora

```sh
curl -fsSL https://raw.githubusercontent.com/mathieu-talarian/nushell-config/main/install.sh | bash
```

This installs nushell (>= 0.116, from the official repo if yours is older) and the CLI
tools via dnf (starship from COPR, carapace from its fury repo). It then clones this
repo to `~/.config/nushell`, moving any existing one aside, registers the core plugins
and makes `nu` your login shell. Re-running it updates everything.

Options: `curl ... | bash -s -- --no-chsh` keeps your login shell, `--no-tools` skips the CLI tools.

## Install on macOS

```sh
brew install nushell starship carapace zoxide atuin eza bat fd fzf direnv neovim
git clone https://github.com/mathieu-talarian/nushell-config ~/.config/nushell
```

## Install on Windows

In PowerShell (not as administrator):

```powershell
irm https://raw.githubusercontent.com/mathieu-talarian/nushell-config/main/install.ps1 | iex
```

This installs [Scoop](https://scoop.sh) if needed, nushell and the CLI tools
(carapace from the `extras` bucket), clones this repo to `%APPDATA%\nushell`,
registers the core plugins and checks that the config loads. Re-running it
updates everything. Set `nu` as the default profile in Windows Terminal yourself.
After `scoop update nu`, run `pluginsync` then `reload`.

Machine-specific or secret settings go in `~/.config/nushell/local.nu`
(`%APPDATA%\nushell\local.nu` on Windows), git-ignored and loaded last by
`conf.d/99-local.nu`.
