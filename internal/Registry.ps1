<#
Registry.ps1
Central in-memory registry for commands. Acts similarly to a lightweight routing table.

Data Structures:
    $script:CommandOrder : string[] preserving insertion order for help listing.
    $script:CommandMap   : Hashtable mapping name -> { Name, Action (ScriptBlock), Description }

Public Functions:
    Register-Command     : Adds or replaces a command definition.
    Get-CommandRegistry  : Returns a snapshot object with Order + Map for read-only usage.

Design Notes:
    - Idempotent: Re-registering a name overwrites Action/Description but keeps single entry in Order.
    - Separation: Dispatch logic lives in pan.ps1; registry only stores metadata.
    - Extensibility: Additional metadata (e.g., Category, Hidden) can be appended to the PSCustomObject
        without altering existing consumers.
    - Thread safety: Not required here (single-run script); if converted to a module used concurrently
        in runspaces, consider synchronization.
#>
$script:CommandOrder = @()
$script:CommandMap = @{}

function Register-Command {
    <#
    .SYNOPSIS
        Register (or update) a named command.
    .PARAMETER Name
        Unique command identifier used on CLI.
    .PARAMETER Action
        ScriptBlock executed when the command is dispatched.
    .PARAMETER Description
        Short human-readable description shown in help.
    .EXAMPLE
        Register-Command -Name 'hello' -Action { 'world' } -Description 'demo command'
    #>
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][ScriptBlock]$Action,
        [Parameter()][string]$Description = ''
    )
    $script:CommandMap[$Name] = [PSCustomObject]@{ Name = $Name; Action = $Action; Description = $Description }
    if (-not $script:CommandOrder.Contains($Name)) { $script:CommandOrder += $Name }
}

function Get-CommandRegistry {
    <#
    .SYNOPSIS
        Retrieve current registry snapshot.
    .OUTPUTS
        PSCustomObject with properties:
          Order (string[]) : insertion order of command names.
          Map   (hashtable): name -> metadata object.
    #>
    [PSCustomObject]@{ Order = $script:CommandOrder; Map = $script:CommandMap }
}
