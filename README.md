# WinOps-Toolkit-by-YBH

A modular PowerShell toolkit for Windows workstation diagnostics, network troubleshooting, and initial setup automation.

Inspired by repetitive PC setup, maintenance, and troubleshooting workflows from campus IT support operations.

## Project Structure
```text
WinOps-Toolkit/
├── config/
│   └── apps.json             # Standard workstation apps for winget provisioning
├── modules/
│   ├── HealthCheck.ps1       # Disk space, physical SMART health, system/RAM summary, Event Viewer logs
│   ├── NetworkTools.ps1      # 3-layer connectivity test, DNS benchmark, fastest DNS apply & DHCP rollback
│   └── Provisioning.ps1      # Missing driver Hardware ID lookup & silent winget app installer
└── reports/                  # Generated local logs and reports (gitignored)
```

## Current Features

### Health Check (`modules/HealthCheck.ps1`)
- **`Get-DiskHealth`**: Scans mounted volumes, calculates total/free GB and usage percentage, and flags drives as `OK`, `WARNING` (>=80%), or `CRITICAL` (>=90%).
- **`Get-SystemSummary`**: Collects hostname, OS version, CPU model, RAM usage/status, and system uptime via CIM (`Get-CimInstance`).
- **`Get-PhysicalDiskHealth`**: Reports physical disk model, media/bus type (NVMe/SATA), capacity, and SMART health status (`Healthy`/`Warning`/`Unhealthy`).
- **`Get-CriticalEvents`**: Queries Windows `System` and `Application` logs via `Get-WinEvent -FilterHashtable` for Critical/Error events in the last 24 hours.

### Network Tools (`modules/NetworkTools.ps1`)
- **`Test-NetworkHealth`**: Runs a 3-layer check (default gateway, internet latency via `1.1.1.1`, DNS resolution via `google.com`) with automated root-cause classification (`NO LOCAL NETWORK`, `NO INTERNET`, `DNS ISSUE`, `OK`).
- **`Measure-DnsSpeed`**: Benchmarks public DNS servers (Cloudflare, Google, Quad9, OpenDNS) using a cold-start warm-up query and a 3-query average.
- **`Set-FastestDns` / `Reset-DnsToDhcp`**: Applies the fastest Primary/Secondary DNS to the active internet adapter (with Admin check and DNS cache flush) and supports one-command rollback to DHCP.

### Provisioning (`modules/Provisioning.ps1`)
- **`Get-MissingDrivers`**: Detects connected PnP devices with missing/broken drivers, extracts Hardware IDs (`DEVPKEY_Device_HardwareIds`), generates official Microsoft Update Catalog links, and saves them to `reports/missing-drivers.txt`.
- **`Install-StandardApps`**: Reads workstation packages from `config/apps.json` and installs them silently via `winget`, supporting a safe `-DryRun` preview mode.

## Usage
```powershell
# Health checks
. .\modules\HealthCheck.ps1
Get-DiskHealth | Format-Table -AutoSize
Get-SystemSummary | Format-List
Get-PhysicalDiskHealth | Format-Table -AutoSize
Get-CriticalEvents | Format-Table -AutoSize

# Network tools (run PowerShell as Administrator for DNS changes)
. .\modules\NetworkTools.ps1
Test-NetworkHealth | Format-List
Measure-DnsSpeed | Format-Table -AutoSize
Set-FastestDns
Reset-DnsToDhcp

# Provisioning
. .\modules\Provisioning.ps1
Get-MissingDrivers | Format-List
Install-StandardApps -DryRun
```

## Roadmap
- [x] Disk space health check (`Get-DiskHealth`)
- [x] System & RAM summary (`Get-SystemSummary`)
- [x] 3-layer network & DNS health check (`Test-NetworkHealth`)
- [x] Fast DNS benchmark, auto-apply & DHCP rollback (`Measure-DnsSpeed`, `Set-FastestDns`, `Reset-DnsToDhcp`)
- [x] Physical disk SMART status & Event Viewer critical log summary (`Get-PhysicalDiskHealth`, `Get-CriticalEvents`)
- [x] Automated provisioning (`Install-StandardApps` + `Get-MissingDrivers`)
- [ ] Main interactive menu (`WinOps-Toolkit.ps1`) & HTML health report generator