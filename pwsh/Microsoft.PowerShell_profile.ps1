[CmdletBinding(SupportsShouldProcess)]
param()

# Queue slow startup work to run after the first prompt is shown.
# Items run in order, one per idle tick, so typing is only blocked briefly.
# Non-interactive shells never become idle, so they skip this work entirely.
function Register-IdleStartup {
  [CmdletBinding()]
  param([Parameter(Mandatory)][scriptblock]$ScriptBlock)

  if ($null -eq $global:IdleStartupQueue) {
    $global:IdleStartupQueue = [System.Collections.Generic.Queue[scriptblock]]::new()
    Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -SupportEvent -Action {
      if ($global:IdleStartupQueue.Count -gt 0) {
        $item = $global:IdleStartupQueue.Dequeue()
        try { & $item }
        catch { $Host.UI.WriteWarningLine("Deferred startup failed: $_") }
      }
      if ($global:IdleStartupQueue.Count -eq 0) {
        Unregister-Event -SubscriptionId $EventSubscriber.SubscriptionId -Force
        Remove-Variable -Name IdleStartupQueue -Scope Global
      }
    }
  }
  $global:IdleStartupQueue.Enqueue($ScriptBlock)
}

#f45873b3-b655-43a6-b217-97c00aa0db58 PowerToys CommandNotFound module
Register-IdleStartup { Import-Module -Name Microsoft.WinGet.CommandNotFound -Global -ErrorAction Stop }
#f45873b3-b655-43a6-b217-97c00aa0db58

# Load config scripts
# This allows for custom configuration scripts to be placed in the Config directory
if (Test-Path -Path "$PSScriptRoot\Config" -PathType Container) {
  $conf = @(Get-ChildItem -Path "$PSScriptRoot\Config" -Recurse -Include *.ps1
    | Where-Object -FilterScript { $_.Name[0] -NE '.' } ` # Exclude hidden files
    | Sort-Object -Property Name) # Sort by name for consistent loading order
  foreach ($conf_script in $conf) {
    # Load each configuration script
    Write-Verbose "Loading configuration script: $($conf_script.FullName)"
    . $conf_script
  }
}