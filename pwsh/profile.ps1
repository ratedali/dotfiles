#region Aliases
New-Alias -Name g -Value git
New-Alias -Name v -Value nvim
New-Alias -Name grep -Value findstr
#endregion Aliases

#region Navigation
function psdir {
  Set-Location -Path (Split-Path $PROFILE.CurrentUserCurrentHost)
}
#endregion

#region Helpers
function which ($command) { 
  Get-Command -Name $command -ErrorAction SilentlyContinue | 
  Select-Object -ExpandProperty Path -ErrorAction SilentlyContinue 
}
#endregion

