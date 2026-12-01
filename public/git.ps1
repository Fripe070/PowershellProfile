function Add-GitChanges {
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }
    git add @args
}

function Get-GitStatus {
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }
    git status @args
}

function Copy-GitRepo {
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }
    git clone @args
}

function Copy-GitRepoCd {
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }

    $dir = $null
    $LASTEXITCODE = 0
    git clone @args 2>&1 | ForEach-Object {
        Write-Host $_
        if ("$_" -match "Cloning into (?:bare repository )?'(.+)'") { $dir = $Matches[1] }
    }
    if ($LASTEXITCODE -ne 0) { return }

    if ($dir -and (Test-Path -LiteralPath $dir -PathType Container)) { Set-Location -LiteralPath $dir }
    else { Write-Warning "Cloned, but couldn't tell which folder to enter" }
}

function Sync-ChildRepos {
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }
    Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName '.git') } | ForEach-Object {
        Write-Host "Pulling $($_.Name)" -ForegroundColor Cyan
        git -C $_.FullName pull --ff-only
    }
}

function Add-GitRepo {
    param ( [Parameter(Mandatory)][string]$Remote )
    if (-not (Assert-Command git -Install 'winget install Git.Git')) { return }
    if (Test-Path .git) { Write-Error "Already a git repository"; return }
    git init -b main
    git add -A
    git commit -m "Initial commit"
    git remote add origin $Remote
    git push -u origin main
}

Set-Alias -Name gita -Description "Alias for 'git add'" -Value Add-GitChanges
Set-Alias -Name gits -Description "Alias for 'git status'" -Value Get-GitStatus
Set-Alias -Name gitc -Description "Alias for 'git clone'" -Value Copy-GitRepo
Set-Alias -Name gitcd -Description "Clones a git repo and cds into it" -Value Copy-GitRepoCd
Set-Alias -Name newgit -Description "Initiates a new git repo and pushes it to the remote" -Value Add-GitRepo
Set-Alias -Name syncall -Description "Runs git pull in all immediate child git repos" -Value Sync-ChildRepos
Set-Alias -Name pullall -Description "Runs git pull in all immediate child git repos" -Value Sync-ChildRepos
