<#
Timer.ps1
Minimal elapsed time utility used to measure total execution time of a dispatched command.

Implementation:
    Stores UTC start/stop DateTime values; converts difference to a compact string.

Extensibility Ideas:
    - Add high-resolution ticks via [System.Diagnostics.Stopwatch] for more precision.
    - Provide formatted output (hh:mm:ss) or JSON.
    - Support multiple named timers with a hashtable.
#>
$script:StartTime = $null
$script:StopTime = $null

function Start-Timer { $script:StartTime = [DateTime]::UtcNow }
function Stop-Timer { $script:StopTime = [DateTime]::UtcNow }
function Get-TimerElapsed {
    <#
    .SYNOPSIS
        Produce elapsed time string between Start-Timer and Stop-Timer.
    .OUTPUTS
        String like '1d2h3m4s' or '0s' if under one second / not started.
    #>
    if (-not $script:StartTime -or -not $script:StopTime) { return '0s' }
    $ts = $script:StopTime - $script:StartTime
    $parts = @()
    if ($ts.Days -gt 0) { $parts += "$($ts.Days)d" }
    if ($ts.Hours -gt 0) { $parts += "$($ts.Hours)h" }
    if ($ts.Minutes -gt 0) { $parts += "$($ts.Minutes)m" }
    if ($ts.Seconds -gt 0) { $parts += "$($ts.Seconds)s" }
    if ($parts.Count -eq 0) { return '0s' }
    return ($parts -join '')
}
