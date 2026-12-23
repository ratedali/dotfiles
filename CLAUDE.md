# CLAUDE.md

Personal dotfiles. This is the `wsl` branch, for Linux under WSL.

## Branches

Each branch is the setup for one platform:

- `master`: Arch Linux desktop.
- `chromeos`: `master` plus small changes for ChromeOS.
- `wsl`: started from `master`; desktop files removed, bash and PowerShell added.
- `windows`: started from `wsl`; Windows only.

Changes for `master` usually suit `chromeos` too. For any other pair, port the change by hand or cherry-pick it; merging would bring in files and paths meant for another platform. Each branch has its own `CLAUDE.md`: keep the current branch's version if they conflict.

## Layout

This branch expects the repo at `~/dotfiles`: `gitconfig` includes the identity files by that path. There is no install script, and the other links aren't recorded. The locations below are the standard ones for each tool. Check the real links (`ls -l`) before relying on them, and remember that a linked file is live as soon as it is saved.

| Repo path | Usual location |
|---|---|
| `bashrc`, `gitconfig`, `gdbinit`, `pam_environment` | `~/.<name>` |
| `nvim/`, `environment.d/` | `~/.config/` |
| `pwsh/` | `~/.config/powershell` |
| `ssh/config` | `~/.ssh/config` |
| `bin/` | a folder on `PATH` |

Some `environment.d/` files (Wayland, Qt, hardware acceleration) come from the desktop setup on `master` and may have no effect here.

## Windows tools used from WSL

- Git signs with GPG4Win on the Windows side: `/mnt/c/Program Files (x86)/GnuPG/bin/gpg.exe`.
- Git's editor, diff and merge tools are VS Code through `code --wait`.

## Shells

- **bash** (`bashrc`): the distribution's default file, with nvm, pyenv and pipx setup added at the end.
- **PowerShell 7 on Linux** (`pwsh/`): `profile.ps1` holds aliases. `Microsoft.PowerShell_profile.ps1` then dot-sources every `Config/**/*.ps1` sorted by file name, so the number prefix sets the order.
  - Use Linux paths and `:` as the `PATH` separator.
  - `Config/99.NVM.ps1` calls `Set-NodeVersion`, which comes from a module that isn't in this repo.
  - `Register-IdleStartup` exists only on `windows`. Port the function before using it here.
  - `Modules/CertifiedTraining` is written here. The other modules are installed copies: update them, don't edit them.

Neovim: `nvim/init.vim` loads `ui.vim`, `mappings.vim`, `autocmd.vim` and `plugins.vim`. `nvim/autoload/plug.vim` is vim-plug itself; don't edit it.

## Checks

There is no test suite. Run the check that matches what you changed:

```sh
bash -n bashrc
git config --file gitconfig --list
pwsh -NoProfile -Command 'Get-ChildItem pwsh/*.ps1, pwsh/Config/*.ps1 | ForEach-Object { $e = $null; $null = [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$e); $e }'
```

No output from the first and last commands means no syntax errors.

## Before committing

- The repo is on GitHub. Check that `gitconfig*` and `ssh/` contain no secrets. `ssh/.gitignore` ignores everything except `config`; keep private keys out of the repo.
- `gitconfig` picks the Git identity by folder, using `IncludeIf` and the `gitconfig-*` files. Put identity settings there, not in `gitconfig`.
