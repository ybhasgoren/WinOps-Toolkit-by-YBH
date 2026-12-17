# WinOps-Toolkit-by-YBH

A modular PowerShell toolkit for Windows workstation diagnostics, network troubleshooting, and initial setup automation.

Inspired by repetitive PC setup, maintenance, and troubleshooting workflows from campus IT support operations.

## Current Features
- **Disk Space Health Check (`Get-DiskHealth`)**: Scans mounted volumes, calculates total/free space and usage percentage, and flags drives as `OK`, `WARNING` (>=80%), or `CRITICAL` (>=90%).
- **System & RAM Summary (`Get-SystemSummary`)**: Collects hostname, OS version, CPU model, RAM usage/status, and system uptime via CIM (`Get-CimInstance`).
- **3-Layer Network Diagnostics (`Test-NetworkHealth`)**: Tests default gateway reachability, internet latency (`1.1.1.1`), and DNS resolution (`google.com`) with automated root-cause classification (`NO LOCAL NETWORK`, `NO INTERNET`, `DNS ISSUE`, `OK`).

## Usage
```powershell
.\modules\HealthCheck.ps1
.\modules\NetworkTools.ps1
```

## Roadmap
- [x] Disk space health check (`Get-DiskHealth`)
- [x] System & RAM summary (`Get-SystemSummary`)
- [x] 3-layer network & DNS health check (`Test-NetworkHealth`)
- [ ] Fast DNS benchmark, auto-apply & DHCP rollback
- [ ] Physical disk SMART status & Event Viewer critical log summary
- [ ] Automated provisioning (`winget` app setup + missing driver Hardware ID lookup)
- [ ] Main interactive menu & HTML health report generator