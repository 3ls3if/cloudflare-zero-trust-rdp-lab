# Read-only inventory of cloudflared Windows services.
$services = Get-CimInstance Win32_Service |
    Where-Object {
        $_.Name -match 'cloudflared' -or $_.DisplayName -match 'cloudflared'
    } |
    Select-Object Name, DisplayName, State, StartMode, StartName, PathName
if ($services) { $services | Format-List }
else { Write-Warning "No cloudflared service found. The connector may be running another way." }
