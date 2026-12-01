$script:Root = $PSScriptRoot

# in load order
$sources = @(
    Get-ChildItem "$PSScriptRoot\private" -Filter *.ps1 # Internal helpers
    Get-ChildItem "$PSScriptRoot\public"  -Filter *.ps1 # Exported commands and aliases
    Get-ChildItem "$PSScriptRoot\config"  -Filter *.ps1 # Session setup
)
foreach ($source in $sources) {
    try { . $source.FullName }
    catch { Write-Warning "FripePowershellProfile: failed to load $($source.Name): $_" }
}

$publicFunctions = Get-ChildItem "$PSScriptRoot\public" -Filter *.ps1 | ForEach-Object {
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$null)
    $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false).Name
}
Export-ModuleMember -Function ($publicFunctions + 'prompt') -Alias *
