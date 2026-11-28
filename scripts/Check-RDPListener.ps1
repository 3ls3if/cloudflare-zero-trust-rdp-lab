<#
.SYNOPSIS
  Read-only check of the Windows Server RDP listener configuration.
.DESCRIPTION
  Does not change firewall rules or enable Remote Desktop.
#>
$ErrorActionPreference = "Stop"
$rdpPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp'
try {
    $configuredPort = (Get-ItemProperty -Path $rdpPath -Name PortNumber).PortNumber
    $listeners = Get-NetTCPConnection -LocalPort $configuredPort -State Listen -ErrorAction SilentlyContinue
    [pscustomobject]@{
        ComputerName    = $env:COMPUTERNAME
        ConfiguredPort  = $configuredPort
        ListenerPresent = [bool]$listeners
        ListenerCount   = @($listeners).Count
        CheckedAt       = Get-Date
    } | Format-List
    if (-not $listeners) {
        Write-Warning "No TCP listener found on configured RDP port $configuredPort."
        exit 1
    }
} catch {
    Write-Error $_
    exit 2
}
