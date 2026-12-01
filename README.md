# Fripe's PowerShell profile

My PowerShell profile, as a module. Made for me, so use it at your own risk.

Run `funcs` to see what it adds and `refresh` to reload after editing.

## Install
Clone it next to your profile and import it from `$PROFILE`:
```ps1
git clone https://github.com/Fripe070/PowershellProfile "$(Split-Path $PROFILE)\FripePowershellProfile"
Add-Content $PROFILE 'Import-Module (Join-Path $PSScriptRoot FripePowershellProfile\FripePowershellProfile.psm1)'
```

## Layout
- `public/` commands, with their aliases at the bottom of each file
- `private/` helpers that aren't exported
- `config/` prompt and PSReadLine
