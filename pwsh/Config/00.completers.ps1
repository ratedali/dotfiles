if (Get-Command -Name dotnet -ErrorAction SilentlyContinue) {
  # PowerShell parameter completion shim for the dotnet CLI
  # <https://www.hanselman.com/blog/how-to-use-autocomplete-at-the-command-line-for-dotnet-git-winget-and-more>
  Register-ArgumentCompleter -Native -CommandName dotnet -ScriptBlock {
    param($commandName, $wordToComplete, $cursorPosition)
    dotnet complete --position $cursorPosition "$wordToComplete" | ForEach-Object {
      [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
  }
}

if (Get-Command -Name git -ErrorAction SilentlyContinue) {
  # pwsh-git-completion 0.0.5
  # <https://www.powershellgallery.com/packages/pwsh-git-completion/0.0.5/Content/pwsh-git-completion.psm1>
  $githelpParseRegex = "(?<= {4})(-{1,2}(?:\w+)(?:(?:-\w+)+)?)(?:, )?(-{1,2}(?:\w+)(?:(?:-\w+)+)?)?"
  Register-ArgumentCompleter -Native -CommandName git -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    $ast = $commandAst.ToString()
    $words = $ast -split '\s+'
    $command = $words | Select-Object -Index 1

    $result = Invoke-Command -ScriptBlock {
      if ($ast -match "^git add") {
        $addableFiles = @(git ls-files --others --exclude-standard -m)
        $alreadyAddedFiles = @($words | Select-Object -Skip 2)
        $addableFiles | Where-Object { $_ -notIn $alreadyAddedFiles }
      }
      elseif ($ast -match "^git rm") {
        $removableFiles = git ls-files
        $removableFiles
      }
      elseif ($ast -match "^git restore") {
        $restorableFiles = git ls-files -m
        $restorableFiles
      }
      elseif ($ast -match "^git (checkout|rebase)") {
        $switchableBranches = git branch -a --format "%(refname:lstrip=2)"
        $switchableBranches
      }
      elseif ($ast -match "^git switch") {
        $switchableBranches = `
        @(git branch --format "%(refname:lstrip=2)") `
          + @(git branch -r --format "%(refname:lstrip=3)")
        $switchableBranches
      }
      else {
        $gitCommands = (git --list-cmds=main,others,alias,nohelpers)
        if (!$gitCommands.Contains($command)) {
          $gitCommands
        }
        else {
          ""
        }
      }
    }

    if ($wordToComplete -match "^-" -and $command) {
      # omg, a monstrosity
      # also 2>&1 since apparently some `git <command> -h` writes to stderr ¯\_(ツ)_/¯
      $flags = (git $command -h 2>&1 | Select-String -Pattern $githelpParseRegex).Matches | ForEach-Object { $_.Groups | Where-Object { $_.Success -and $_.Name -ne 0 } } | ForEach-Object { $_.Value }
      $result = @($result) + @($flags)
    }


    $result = @($result)
    $result -like "*$wordToComplete*"
  }
}

if (Get-Command -Name winget -ErrorAction SilentlyContinue) {
  # winget parameter completion
  # <https://gist.github.com/shanselman/25f5550ad186189e0e68916c6d7f44c3>
  Register-ArgumentCompleter -Native -CommandName winget -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    [Console]::InputEncoding = [Console]::OutputEncoding = $OutputEncoding = [System.Text.Utf8Encoding]::new()
    $Local:word = $wordToComplete.Replace('"', '""')
    $Local:ast = $commandAst.ToString().Replace('"', '""')
    winget complete --word="$Local:word" --commandline "$Local:ast" --position $cursorPosition | ForEach-Object {
      [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
  }
}

if (Get-Command -Name gh -ErrorAction SilentlyContinue) {
  # GitHub CLI parameter completion
  Invoke-Expression -Command (gh completion -s powershell | Out-String)
}
