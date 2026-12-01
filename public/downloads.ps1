function Get-AudioYTDLP {
    param ( [Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Url )
    if (-not (Assert-Command yt-dlp -Install 'winget install yt-dlp.yt-dlp')) { return }

    yt-dlp -f bestaudio/best --embed-thumbnail --embed-metadata -x --audio-format mp3 --audio-quality 0 `
        --output "%(fulltitle)s [%(id)s].%(ext)s" @Url
}

function Get-File {
    if (-not (Assert-Command curl.exe)) { return }
    curl.exe -OJL @args
}

Set-Alias -Name music-dl -Value Get-AudioYTDLP
Set-Alias -Name audio-dl -Value Get-AudioYTDLP
Set-Alias -Name dl -Value Get-File
