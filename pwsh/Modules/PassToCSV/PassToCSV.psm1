function Import-PassPassword {
  <#
    .SYNOPSIS
        Exports Unix pass-style passwords to CSV format.

    .DESCRIPTION
        This function allows exporting passwords stored in Unix pass format to a CSV file.
        Parses GPG-encrypted password files and extracts structured data into CSV format.

    .PARAMETER PasswordFilePath
        Path to the GPG-encrypted password file to decrypt and parse.

    .PARAMETER DecryptionKey
        Optional decryption key for the GPG file.

    .EXAMPLE
        Export-PassToCSV -PasswordFilePath "C:\path\to\pass.gpg"
        Export-PassToCSV -PasswordFilePath "C:\path\to\pass.gpg" -DecryptionKey "mykey"
    #>
  [CmdletBinding()]
  param(
    [Parameter(
      Mandatory,
      ValueFromPipeline,
      ValueFromPipelineByPropertyName,
      HelpMessage = 'Path to the GPG-encrypted password file'
    )]
    [ValidateScript({ Test-Path $_ })]
    [string]$PasswordFilePath,

    [Parameter(Mandatory = $false, HelpMessage = 'Optional decryption key')]
    [string]$DecryptionKey
  )

  process {
    # Column name mapping for unified output
    $columnMapping = @{
      'login'    = 'Login'
      'user'     = 'Login'
      'username' = 'Login'
      'email'    = 'Login'
      'account'  = 'Login'
      'url'      = 'URL'
      'uri'      = 'URL'
      'link'     = 'URL'
    }

    try {
      # Decrypt the GPG file
      if ($DecryptionKey) {
        $decryptedContent = gpg --decrypt --quiet --batch --passphrase $DecryptionKey $PasswordFilePath 2>$null
      }
      else {
        $decryptedContent = gpg --decrypt --quiet $PasswordFilePath 2>$null
      }

      if (-not $decryptedContent) {
        Write-Error "Failed to decrypt the password file. Ensure GPG is installed and the file is valid."
        return
      }

      # Parse the decrypted content
      $lines = $decryptedContent -split "`n"
      $passwordObj = @{}

      for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i].Trim()

        # Skip empty lines
        if ([string]::IsNullOrWhiteSpace($line)) {
          continue
        }

        # First line is the password
        if ($i -eq 0) {
          $passwordObj['Password'] = $line
          continue
        }

        # Skip separators (lines of dashes or equals signs)
        if ($line -match '^[-=]+$') {
          continue
        }

        # Skip comments (lines starting with #)
        if ($line.StartsWith('#')) {
          continue
        }

        # Parse column: data format
        if ($line -match '^([^:]+):\s*(.*)$') {
          $columnName = $matches[1].Trim().ToLower()
          $columnValue = $matches[2].Trim()

          # Map column name to unified name if exists
          $unifiedColumnName = if ($columnMapping.ContainsKey($columnName)) {
            $columnMapping[$columnName]
          }
          else {
            $columnName
          }

          $passwordObj[$unifiedColumnName] = $columnValue
        }
      }

      [PSCustomObject]$passwordObj
    }
    catch {
      Write-Error "An error occurred while processing the password file: $_"
    }
  }
}

Export-ModuleMember -Function Import-PassPassword
