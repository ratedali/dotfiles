# CLAUDE.md

Personal dotfiles. This is the `windows` branch.

## Branches

Each branch is the setup for one platform:

- `master`: Arch Linux desktop.
- `chromeos`: `master` plus small changes for ChromeOS.
- `wsl`: started from `master`; desktop files removed, bash and PowerShell added.
- `windows`: started from `wsl`; Windows only.

Changes for `master` usually suit `chromeos` too. For any other pair, port the change by hand or cherry-pick it; merging would bring in files and paths meant for another platform. Each branch has its own `CLAUDE.md`: keep the current branch's version if they conflict.

## Edits are live

The files in use are symlinks into this repo, so saving a file (or switching branches) changes the running system immediately:

| Repo path | Linked from |
|---|---|
| `gitconfig`, `gitconfig-personal`, `gitconfig-uds` | `~/.gitconfig`, `~/.gitconfig-personal`, `~/.gitconfig-uds` |
| `ssh/config` | `~/.ssh/config` |
| `pwsh/` | `~/Documents/PowerShell` |

- `git config --global` writes to the tracked `gitconfig`, and `Install-Module` for the current user writes to `pwsh/Modules`. Check `git status` after running either.
- The repo is on GitHub. Before committing, check that `gitconfig` and `ssh/` contain no secrets or employer-specific settings.
- Commits are GPG-signed. If signing fails, report it; don't bypass it.

## PowerShell (`pwsh/`)

Targets PowerShell 7 (`pwsh`), not Windows PowerShell 5.1. Style rules are in [pwsh/AGENT.md](pwsh/AGENT.md).

Load order:

1. `profile.ps1`: aliases and small helpers.
2. `Microsoft.PowerShell_profile.ps1`: defines `Register-IdleStartup`, then dot-sources every `Config/**/*.ps1` sorted by file name. The number prefix sets the order.
3. After the first prompt: blocks queued with `Register-IdleStartup`, one per idle tick, in the order they were queued.

### Keep startup fast

Wrap slow work, such as module imports, in `Register-IdleStartup`:

```powershell
Register-IdleStartup { Import-Module -Name SomeModule -Global -ErrorAction Stop }
```

- `-Global` makes the import visible in the session. `-ErrorAction Stop` turns a failed import into a warning instead of hiding it.
- Anything that depends on a deferred module, such as its key bindings, belongs in the same block. See `Config/99.fzf.ps1`.
- Don't defer what the first prompt needs, such as oh-my-posh.
- Keep the GUID comment lines around the WinGet CommandNotFound import; PowerToys uses them to manage that block.

### Modules

`CertifiedTraining` and `PassToCSV` are written here. Everything else in `Modules/` is installed from the PowerShell Gallery and committed as is: update it, don't edit it.

### Testing

There is no test suite. Check syntax from the repo root:

```powershell
Get-ChildItem pwsh/*.ps1, pwsh/Config/*.ps1 | ForEach-Object { $e = $null; $null = [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$e); $e }
```

No output means no errors. Then open a new interactive terminal: deferred blocks never run under `pwsh -Command`, and PSReadLine prediction errors there are expected because the output is redirected.

Startup time depends heavily on CPU load, so compare several runs before and after a change on a quiet machine.

## App lists

`winget-apps.json` and `msstore-apps.json` are `winget export` files. Regenerate them instead of editing by hand.
