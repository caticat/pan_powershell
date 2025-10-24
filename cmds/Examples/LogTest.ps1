<#
LogTest.ps1
Example command demonstrating auto-loaded Logger module usage.
#>

Register-Command -Name 'logtest' -Action {
    Write-Info "This is an info message"
    Write-Success "This is a success message"
    Write-Warning "This is a warning message"
    "Log test completed"
} -Description 'test logging functionality'