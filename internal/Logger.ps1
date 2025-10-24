<#
Logger.ps1
Simple logging utility for pan.ps1 commands.

Functions:
  Write-Info    : Output informational messages with timestamp
  Write-Success : Output success messages in green
  Write-Warning : Output warning messages in yellow
#>

function Write-Info {
    param([string]$Message)
    $timestamp = Get-Date -Format 'HH:mm:ss'
    Write-Host "[$timestamp] INFO: $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    $timestamp = Get-Date -Format 'HH:mm:ss'
    Write-Host "[$timestamp] SUCCESS: $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    $timestamp = Get-Date -Format 'HH:mm:ss'
    Write-Host "[$timestamp] WARNING: $Message" -ForegroundColor Yellow
}