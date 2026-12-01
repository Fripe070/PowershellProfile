# Reads .git/HEAD directly instead of spawning git
function Get-GitBranch {
    $dir = $PWD.ProviderPath
    while ($dir) {
        $git = Join-Path $dir '.git'
        if (Test-Path -LiteralPath $git -PathType Container) { break }
        if (Test-Path -LiteralPath $git -PathType Leaf) {
            if ((Get-Content -LiteralPath $git -TotalCount 1) -match '^gitdir:\s*(.+)$') {
                $git = [IO.Path]::GetFullPath($Matches[1], $dir)
                break
            }
        }
        $dir = Split-Path $dir -Parent
    }
    if (-not $dir) { return }

    $head = Join-Path $git 'HEAD'
    if (-not (Test-Path -LiteralPath $head)) { return }
    $content = Get-Content -LiteralPath $head -TotalCount 1
    if ($content -match '^ref: refs/heads/(.+)$') { $Matches[1] }
    elseif ($content.Length -ge 7) { $content.Substring(0, 7) }
}
