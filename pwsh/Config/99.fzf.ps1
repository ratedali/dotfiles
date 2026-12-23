if (Get-Command -Name fzf -ErrorAction SilentlyContinue) {
  $env:FZF_DEFAULT_COMMAND="fd --type f --strip-cwd-prefix"
  $env:FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  Import-Module PSFzf
  Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f' -PSReadlineChordReverseHistory 'Ctrl+r'
  Set-PsFzfOption -EnabledFd
  Set-PSReadLineKeyHandler -Key Tab -ScriptBlock { Invoke-FzfTabCompletion }
  Write-Verbose "fzf initialized successfully."
}
else {
  Write-Warning "fzf command not found. Skipping initialization."
}
