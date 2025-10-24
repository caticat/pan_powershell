<#
Test.ps1
Example of a command script. Any *.ps1 file under the cmds/ tree is auto-loaded.
Pattern:
	1. Optionally declare helper functions.
	2. Call Register-Command with -Name, -Action, -Description.

The -Action ScriptBlock should not assume global variables beyond those set by pan.ps1.
It receives any extra CLI arguments after the command name (handled by dispatcher).
#>
Register-Command -Name 'test' -Action { 'test command executed' } -Description 'test api call'
