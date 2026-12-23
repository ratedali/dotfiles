# PowerShell Dotfiles - AI Coding Agent Instructions

## Project Overview
This is a **PowerShell dotfiles repository** for configuring a personal development shell environment. It provides a modular profile system with auto-loading configuration, integrated tools (oh-my-posh, PSReadLine, zoxide), and environment setup for multiple languages/runtimes.

## Architecture & Loading System

### Main Entry Point
- **`Microsoft.PowerShell_profile.ps1`** - Standard PowerShell profile auto-loaded on shell startup
  - Loads `Microsoft.WinGet.CommandNotFound` module for CLI discoverability
  - Recursively discovers and executes all `.ps1` files in the `Config/` directory, sorted by filename
  - Uses `Write-Verbose` to log loaded scripts when debugging

### Configuration Module Pattern
All functionality is in `Config/` with **numbered prefix convention** (00-99):
- **00.x** files: Base dependencies (imports, PSReadLine, shell integrations)
- **10-89**: Feature-specific configs
- **90.x**: Shell themes/prompts
- **99.x**: Post-initialization tools

**Key files:**
- `Config/00.Import-Modules.ps1` - Imports Terminal-Icons module
- `Config/00.PSReadLine.ps1` - Console input/history handling (643 lines, extensive keybindings)
- `Config/00.completers.ps1` - Register argument completers for dotnet, winget, gh CLI
- `Config/00.miniconda.ps1` - Conda environment activation via `Enable-Conda` function
- `Config/90.oh-my-posh.ps1` - Prompt theming via oh-my-posh (references `default.omp.json`)
- `Config/99.zoxide.ps1` - Smart directory navigation

### External Configuration
- **`default.omp.json`** - oh-my-posh theme with language-specific prompt segments (Node, npm, Python, .NET)
- **`powershell.config.json`** - ExecutionPolicy (RemoteSigned) and experimental features

## Code Conventions & Patterns

### PowerShell Style Guide
- **Function naming:** PascalCase following [approved verbs](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-powershell-commands)
- **Aliases:** kebab-case (e.g., `g` → git, `v` → code)
- **Advanced functions:** Use `[CmdletBinding()]` attribute
- **Path handling:** Always use `Join-Path` and `Test-Path` (see `Config/00.miniconda.ps1` and `Config/90.oh-my-posh.ps1`)
- **Code organization:** Use `#region` / `#endregion` blocks (see `profile.ps1`)
- **Debug output:** Use `Write-Verbose` instead of `Write-Host`

### Example Pattern: Conditional Tool Initialization
```powershell
# From Config/00.completers.ps1 and Config/99.zoxide.ps1
if (Get-Command -Name <tool> -ErrorAction SilentlyContinue) {
  # Safe initialization - prevents errors if tool not installed
  # Use error action preferences to handle missing commands gracefully
} else {
  Write-Warning "Tool not found. Skipping initialization."
}
```

## Critical Developer Workflows

### Testing & Validation
- **Test profile loading:** `pwsh -NoProfile -Command "& '$PROFILE'"`
- **Validate syntax:** `pwsh -Command "Get-Command -Name 'function_name'"`
- **Test specific config:** `. .\Config\filename.ps1`
- **Debug loading:** `pwsh -Verbose` to see all loaded config scripts

### Development Iteration
1. Make changes in `Config/` or `profile.ps1`
2. For immediate testing, dot-source the modified file: `. .\Config\<filename>.ps1`
3. Use `Write-Verbose` to trace execution during debugging
4. Verify path resolution in profiles uses `$PSScriptRoot` and `Split-Path` (not hardcoded paths)

### Common Integration Points
- **Conda:** Call `Enable-Conda` function (from `00.miniconda.ps1`) to activate environments
- **CLI Completers:** Added via `Register-ArgumentCompleter` in `00.completers.ps1` for dotnet, winget, gh
- **Shell Prompt:** Controlled by oh-my-posh theme file (`default.omp.json`)

## Key Dependencies & External Tools

- **oh-my-posh** - Prompt engine (theme in `default.omp.json`)
- **PSReadLine** - Console input/history features
- **Terminal-Icons** - File/folder icons in listings
- **zoxide** - Smart directory navigation (`cd` replacement)
- **Miniconda/Conda** - Python environment management
- **scoop-search** - Package search integration
- **WinGet CLI** - Windows package management
- **GitHub CLI** - GitHub operations

## When Adding New Features

1. **Create a new file** in `Config/` with appropriate numbering (e.g., `Config/15.my-feature.ps1`)
2. **Use safe initialization pattern** - check `Get-Command` before using external tools
3. **Use `Join-Path`** for all file path operations
4. **Use `Write-Verbose`** for debug output, not `Write-Host`
5. **Test with:** `pwsh -NoProfile -Command ". './Config/15.my-feature.ps1'"`
6. **Verify no hardcoded paths** - use `$PSScriptRoot` and environment variables
