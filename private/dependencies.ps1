function Assert-Command {
    param (
        [Parameter(Mandatory)][string]$Name,
        [string]$Install
    )
    if (Get-Command $Name -CommandType Application, Cmdlet, Function -ErrorAction SilentlyContinue) { return $true }

    $message = "'$Name' is not installed or not on PATH."
    if ($Install) { $message += " Install it with: $Install" }
    Write-Error $message -Category ObjectNotFound
    $false
}
