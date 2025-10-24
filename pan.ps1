#!/usr/bin/env pwsh
<#!
pan.ps1 (entry point)

Responsibilities:
    - Initialize strict mode & error preferences.
    - Resolve root paths and dot-source internal modules.
    - Register built-in commands (help, version, alias '?').
    - Load user command scripts from cmds/ recursively.
    - Dispatch command based on first CLI argument, forwarding remaining args.
    - Measure execution time via Timer module.

Extending:
    - To add a new command, create a *.ps1 file anywhere under cmds/ and call Register-Command.
    - To add cross-cutting utilities, put a script in internal/ and dot-source it here.
    - Consider converting internal scripts to a PowerShell module (.psm1) if re-use outside pan.ps1 is needed.

Error Handling:
    - $ErrorActionPreference = 'Stop' ensures failures exit early; dispatcher currently exits with code 1 on unknown command.
    - Add try/catch around action invocation for custom formatting if desired.

Versioning:
    - Update version in built-in 'version' action; could be externalized to a VERSION file.
#>
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$internal = Join-Path $root 'internal'
$cmdsDir = Join-Path $root 'cmds'

# load internal modules -------------------------------------------------------
# Auto-load all *.ps1 files from internal/ directory (non-recursive for core modules)
Get-ChildItem -Path $internal -Filter '*.ps1' | ForEach-Object { . $_.FullName }

# built-in commands -----------------------------------------------------------
Register-Command -Name 'version' -Action { '0.0.1' } -Description 'show version'

# Define help logic as a script block to avoid conflicts with built-in 'help'
$helpAction = {
    $reg = Get-CommandRegistry
    'Usage: pan.ps1 <command> [args]'
    'Commands:'
    foreach ($name in $reg.Order) {
        $item = $reg.Map[$name]
        "  $($item.Name) - $($item.Description)"
    }
}

Register-Command -Name '?' -Action $helpAction -Description 'show help'
Register-Command -Name 'help' -Action $helpAction -Description 'show help'

# load command scripts --------------------------------------------------------
# Every *.ps1 file under cmds/ may call Register-Command to augment the registry.
Get-ChildItem -Path $cmdsDir -Filter '*.ps1' -Recurse | ForEach-Object { . $_.FullName }

# dispatch --------------------------------------------------------------------
if ($args.Count -eq 0) { & $helpAction; exit 0 }
$name = $args[0]
$reg = Get-CommandRegistry
if (-not $reg.Map.ContainsKey($name)) { & $helpAction; exit 1 }
$action = $reg.Map[$name].Action
$remaining = @()
if ($args.Count -gt 1) { $remaining = $args[1..($args.Count-1)] }
Start-Timer
try {
    & $action @remaining
}
catch {
    Write-Error "Command '$name' failed: $($_.Exception.Message)"
    exit 1
}
finally {
    Stop-Timer
    "Total time: $(Get-TimerElapsed)"
}
