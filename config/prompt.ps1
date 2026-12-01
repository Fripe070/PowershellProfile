$env:VIRTUAL_ENV_DISABLE_PROMPT = 1

$script:IsAdmin = $IsWindows -and ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

function Prompt {
    $success = $?
    $s = $PSStyle
    $out = [System.Text.StringBuilder]::new()

    $badges = ''
    if (Test-Path variable:/PSDebugContext) { $badges += '🛠️' }
    if ($script:IsAdmin) { $badges += "$($s.Foreground.Yellow)⚡$($s.Reset)" }
    $inFileSystem = $PWD.Provider.Name -eq 'FileSystem'
    if ($inFileSystem -and ((Get-Item -LiteralPath $PWD.ProviderPath -Force -ErrorAction Ignore).Attributes -band [IO.FileAttributes]::ReadOnly)) {
        $badges += '🔒'
    }
    if ($badges) { [void]$out.Append("$badges ") }

    [void]$out.Append("$($s.Foreground.Blue)$($PWD.Path)$($s.Reset)")

    # The prompt must never throw, or the shell becomes unusable
    $branch = if ($inFileSystem) { try { Get-GitBranch } catch {} }
    if ($branch) { [void]$out.Append(" $($s.Foreground.Red)($branch)$($s.Reset)") }
    if ($env:VIRTUAL_ENV) { [void]$out.Append(" $($s.Foreground.Blue)(venv)$($s.Reset)") }

    $color = if ($success) { $s.Foreground.White } else { $s.Foreground.Red }
    [void]$out.Append(" $($s.Foreground.White)$('$' * $nestedPromptLevel)$color`$$($s.Reset) ")
    $out.ToString()
}
