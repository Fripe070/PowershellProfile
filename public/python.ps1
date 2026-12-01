function Enter-Venv {
    param ( [string]$Path = $PWD )

    foreach ($folder in "venv", ".venv") {
        $activate = Join-Path $Path $folder "Scripts\activate.ps1"
        if (Test-Path -Path $activate -PathType Leaf) { return . $activate }
    }
    Write-Error "No virtual environment found in $Path"
}

function New-Venv {
    if (-not (Assert-Command uv -Install 'winget install astral-sh.uv')) { return }
    uv venv --seed @args
    if ($LASTEXITCODE -eq 0) { Enter-Venv }
}

function Install-PyRequirements {
    if (-not (Assert-Command uv -Install 'winget install astral-sh.uv')) { return }
    if (-not (Test-Path requirements.txt)) { Write-Error "No requirements.txt in $PWD"; return }
    uv pip install -Ur requirements.txt @args
}

function Invoke-IPython {
    if (-not (Assert-Command python -Install 'winget install Python.Python.3.13')) { return }
    python -m IPython @args
}

Set-Alias -Name ipython -Description "Runs IPython" -Value Invoke-IPython
Set-Alias -Name ipy -Description "Runs IPython" -Value Invoke-IPython
Set-Alias -Name activate -Description "Activate a python virtual environment" -Value Enter-Venv
Set-Alias -Name venv -Description "Creates and enters a python virtual environment" -Value New-Venv
Set-Alias -Name reqs -Description "Installs python requirements" -Value Install-PyRequirements
