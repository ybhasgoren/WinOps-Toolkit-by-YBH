# WinOps-Toolkit-by-YBH

A modular PowerShell toolkit for Windows workstation diagnostics, network troubleshooting, and initial setup automation.

Inspired by repetitive PC setup, maintenance, and troubleshooting workflows from campus IT support operations.

## Current Features
- **Disk Space Health Check (`Get-DiskHealth`)**: Scans mounted volumes, calculates total/free space and usage percentage, and flags drives as `OK`, `WARNING` (>=80%), or `CRITICAL` (>=90%).
- **System & RAM Summary (`Get-SystemSummary`)**: Collects hostname, OS version, CPU model, RAM usage/status, and system uptime via CIM (`Get-CimInstance`).
- **3-Layer Network Diagnostics (`Test-NetworkHealth`)**: Tests default gateway reachability, internet latency (`1.1.1.1`), and DNS resolution (`google.com`) with automated root-cause classification (`NO LOCAL NETWORK`, `NO INTERNET`, `DNS ISSUE`, `OK`).
- **Fast DNS Benchmark & Switcher (`Measure-DnsSpeed`, `Set-FastestDns`, `Reset-DnsToDhcp`)**: Benchmarks public DNS servers (warm-up + 3-query average), applies the fastest Primary/Secondary DNS to the active internet adapter (Admin required), and supports one-command rollback to DHCP.
- **Physical Disk SMART Health (`Get-PhysicalDiskHealth`)**: Reports physical disk model, media/bus type (NVMe/SATA), capacity, and SMART health status (`Healthy`/`Warning`/`Unhealthy`).
- **Event Viewer Critical Log Summary (`Get-CriticalEvents`)**: Queries `System` and `Application` logs via `Get-WinEvent -FilterHashtable` for Critical/Error events in the last 24 hours.

## Usage
```powershell
.\modules\HealthCheck.ps1
. .\modules\NetworkTools.ps1
Test-NetworkHealth | Format-List
Measure-DnsSpeed | Format-Table -AutoSize
Set-FastestDns
Reset-DnsToDhcp
```

## Roadmap
- [x] Disk space health check (`Get-DiskHealth`)
- [x] System & RAM summary (`Get-SystemSummary`)
- [x] 3-layer network & DNS health check (`Test-NetworkHealth`)
- [X] Fast DNS benchmark, auto-apply & DHCP rollback
- [X] Physical disk SMART status & Event Viewer critical log summary
- [ ] Automated provisioning (`winget` app setup + missing driver Hardware ID lookup)
- [ ] Main interactive menu & HTML health report generator