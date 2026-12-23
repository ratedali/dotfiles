# CLAUDE.md

Personal dotfiles. This is the `chromeos` branch.

## Branches

Each branch is the setup for one platform:

- `master`: Arch Linux desktop.
- `chromeos`: `master` plus small changes for ChromeOS.
- `wsl`: started from `master`; desktop files removed, bash and PowerShell added.
- `windows`: started from `wsl`; Windows only.

Changes for `master` usually suit `chromeos` too. For any other pair, port the change by hand or cherry-pick it; merging would bring in files and paths meant for another platform. Each branch has its own `CLAUDE.md`: keep the current branch's version if they conflict.

## Difference from `master`

The only change so far is in `gitconfig`: credentials use the libsecret helper at `/usr/share/doc/git/contrib/credential/libsecret/`. Everything else is inherited, including desktop files that may not apply on ChromeOS (`xinitrc`, `redshift/`, `nftables.conf`, `systemd/`). Make changes that aren't specific to ChromeOS on `master`, and keep this branch's differences small.

## Layout

There is no install script, and the repo doesn't record where files are linked. The locations below are the standard ones for each tool. Check the real links (`ls -l`) before relying on them, and remember that a linked file is live as soon as it is saved.

| Repo path | Usual location |
|---|---|
| `fish/`, `nvim/`, `mpv/`, `gtk-3.0/`, `redshift/`, `environment.d/` | `~/.config/` |
| `systemd/` | `~/.config/systemd/user/` |
| `gitconfig*`, `gdbinit`, `gtkrc-2.0`, `Xresources`, `xinitrc`, `pam_environment` | `~/.<name>` |
| `ssh/config` | `~/.ssh/config` |
| `nftables.conf` | `/etc/nftables.conf` (system firewall, needs root) |
| `bin/` | a folder on `PATH` |

## Conventions

- **Environment variables:** session-wide ones go in `environment.d/`, where the number prefix sets the order. `EDITOR` and `PAGER` are also set in `fish/config.fish` and `pam_environment`, so change them in all three.
- **fish:** `fish/fish_plugins` lists the plugins, which are managed with fisher. Most of `fish/functions`, `fish/completions` and `fish/conf.d` is installed plugin code: update it with `fisher update`, don't edit it. Hand-written files include `conf.d/aliases.fish`, `conf.d/greeting.fish` and `conf.d/oh-my-posh.fish`. The prompt uses `~/.config/oh-my-posh/default.omp.json`, which isn't in this repo.
- **Neovim:** `nvim/init.vim` loads `ui.vim`, `mappings.vim`, `autocmd.vim` and `plugins.vim`. `nvim/autoload/plug.vim` is vim-plug itself; don't edit it.
- **systemd:** `battery-monitor.service` runs `~/.bin/battery_notifier.sh`, which isn't in this repo.

## Checks

There is no test suite. Run the check that matches what you changed:

```sh
printf '%s\n' fish/config.fish fish/conf.d/*.fish | xargs -n1 fish --no-execute
printf '%s\n' bin/gpu_run.sh bin/mcwrapper xinitrc | xargs -n1 sh -n
systemd-analyze --user verify systemd/*.service systemd/*.timer
sudo nft --check --file nftables.conf
git config --file gitconfig --list
```

## Packages

`pacmanfile` and `aurfile` are inherited from `master` and list Arch packages. Check which package manager this machine uses before relying on them.

## Before committing

- The repo is on GitHub. Check that `gitconfig*` and `ssh/` contain no secrets. `ssh/.gitignore` ignores everything except `config`; keep private keys out of the repo.
- `gitconfig` picks the Git identity by folder, using `IncludeIf` and the `gitconfig-*` files. Put identity settings there, not in `gitconfig`.
