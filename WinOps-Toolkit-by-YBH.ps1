. "$PSScriptRoot\modules\HealthCheck.ps1"
. "$PSScriptRoot\modules\NetworkTools.ps1"
. "$PSScriptRoot\modules\Provisioning.ps1"

$mode = if (Test-IsAdmin) { "ADMIN" } else { "STANDARD USER" }

do {
    Clear-Host
    Write-Host "==============================================" -ForegroundColor Cyan
    Write-Host "         WinOps-Toolkit-by-YBH (v1.0.2)         " -ForegroundColor Cyan
    Write-Host "  Host: $env:COMPUTERNAME | Mode: $mode"       -ForegroundColor DarkGray
    Write-Host "==============================================" -ForegroundColor Cyan
    Write-Host "[1]  Export Full HTML Health Report"
    Write-Host "[2]  Disk Space Health Check"
    Write-Host "[3]  System & RAM Summary"
    Write-Host "[4]  Physical Disk Health (SMART)"
    Write-Host "[5]  Critical & Error Events (24h)"
    Write-Host "----------------------------------------------" -ForegroundColor DarkGray
    Write-Host "[6]  Network & DNS Health Check"
    Write-Host "[7]  Benchmark DNS Speed"
    Write-Host "[8]  Apply Fastest DNS (Admin)"
    Write-Host "[9]  Reset DNS to DHCP (Admin)"
    Write-Host "----------------------------------------------" -ForegroundColor DarkGray
    Write-Host "[10] Check Missing Drivers (Hardware ID + URL)"
    Write-Host "[11] Install Standard Apps (Dry Run Preview)"
    Write-Host "[12] Install Standard Apps (winget)"
    Write-Host "[0]  Exit" -ForegroundColor Yellow
    Write-Host ""
    $choice = Read-Host "Select an option"
        switch ($choice) {
        "1"  { Export-HealthReport }
        "2"  { Get-DiskHealth | Format-Table -AutoSize | Out-Host }
        "3"  { Get-SystemSummary | Format-List | Out-Host }
        "4"  { Get-PhysicalDiskHealth | Format-Table -AutoSize | Out-Host }
        "5"  { Get-CriticalEvents | Format-Table -AutoSize | Out-Host }
        "6"  { Test-NetworkHealth | Format-List | Out-Host }
        "7"  { Measure-DnsSpeed | Format-Table -AutoSize | Out-Host }
        "8"  { Set-FastestDns }
        "9"  { Reset-DnsToDhcp }
        "10" { Get-MissingDrivers | Format-List | Out-Host }
        "11" { Install-StandardApps -DryRun }
        "12" { Install-StandardApps }
        "0"  { Write-Host "Exiting WinOps-Toolkit..." -ForegroundColor Yellow }
        default { Write-Host "Invalid option. Please try again." -ForegroundColor Red }
    }
    if($choice -ne "0") {
        Write-Host ""
        Read-Host "Press Enter to return to menu"
    }
}   while($choice -ne "0")    