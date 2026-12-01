function Open-CurrentDir { explorer.exe . }

function Get-FancyChildItem {
    if (-not (Get-Module Terminal-Icons) -and (Get-Module -ListAvailable Terminal-Icons)) {
        Import-Module Terminal-Icons
    }
    Get-ChildItem @args
}

function New-Directory {
    param ( [Parameter(Mandatory)][string]$Path )
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Set-Location -LiteralPath $Path
}

function Set-FileTime {
    param ( [Parameter(Mandatory)][string[]]$Path )
    foreach ($p in $Path) {
        if (Test-Path -LiteralPath $p) { (Get-Item -LiteralPath $p).LastWriteTime = Get-Date }
        else { New-Item -ItemType File -Path $p | Out-Null }
    }
}

function Update-Env {
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [Environment]::GetEnvironmentVariable("Path", "User")
    Write-Host "Path reloaded"
}

function Update-Profile {
    Import-Module "$script:Root\FripePowershellProfile.psm1" -Force -Global
    Write-Host "Profile module reloaded (other parts of `$PROFILE need a new session)"
}

function Update-All {
    Update-Env
    Update-Profile
}

function New-Symlink {
    param ( [Parameter(Mandatory)]$Target, [Parameter(Mandatory)]$Link )
    New-Item -Path $Link -ItemType SymbolicLink -Value $Target
}

function Get-CodeFromName {
    param ( [Parameter(Mandatory)][string]$Name )
    $cmd = Get-Command $Name
    while ($cmd.CommandType -eq 'Alias') { $cmd = $cmd.ResolvedCommand }
    if ($cmd.ScriptBlock) { $cmd.ScriptBlock } else { $cmd.Definition }
}

function Get-Functions {
    Get-Command -Module FripePowershellProfile | Sort-Object CommandType, Name |
        Select-Object CommandType, Name
}

function .. { Set-Location .. }
function ... { Set-Location ../.. }

# Replaces the built-in ls, so it has to be set in the global scope
Set-Alias -Name ls -Value Get-FancyChildItem -Option AllScope -Scope Global -Force
Set-Alias -Name which -Value Get-Command
Set-Alias -Name here -Description "Opens the current directory in explorer" -Value Open-CurrentDir
Set-Alias -Name refresh -Description "Reloads the environment and profile module" -Value Update-All
Set-Alias -Name symlink -Value New-Symlink
Set-Alias -Name functions -Description "Lists custom profile commands" -Value Get-Functions
Set-Alias -Name funcs -Description "Lists custom profile commands" -Value Get-Functions
Set-Alias -Name c -Value Clear-Host
Set-Alias -Name mkcd -Description "Creates a directory and enters it" -Value New-Directory
Set-Alias -Name touch -Value Set-FileTime
