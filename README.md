# WinOps-Toolkit-by-YBH

A modular PowerShell toolkit for Windows workstation diagnostics, network troubleshooting, and initial setup automation — built for zero-dependency execution on any Windows 10/11 machine.

Inspired by repetitive PC setup, hardware diagnostics, and maintenance workflows from campus IT support operations.

## Screenshots

### Interactive CLI Menu
![WinOps-Toolkit Menu](docs/menu.png)

### HTML System Audit Report
![WinOps-Toolkit HTML Report](docs/report.png)

## Quick Start
1. Download the latest release ZIP from the **Releases** tab and extract it.
2. Double-click **`Start-WinOps.bat`** (or right-click → **Run as Administrator** for DNS changes).
3. *(If running `.ps1` scripts directly from a downloaded ZIP, unblock files first: `Get-ChildItem -Recurse | Unblock-File`)*

## Project Structure
```text
WinOps-Toolkit/
├── Start-WinOps.bat          # One-click launcher (ExecutionPolicy Bypass)
├── WinOps-Toolkit.ps1        # Main interactive menu
├── config/
│   └── apps.json             # Standard workstation apps for winget provisioning
├── modules/
│   ├── HealthCheck.ps1       # Disk space, SMART health, system/RAM summary, Event Logs, HTML report
│   ├── NetworkTools.ps1      # 3-layer connectivity check, DNS benchmark, fastest DNS & DHCP rollback
│   └── Provisioning.ps1      # Missing driver Hardware ID lookup & silent winget app installer
├── docs/                     # Documentation screenshots
└── reports/                  # Generated local HTML reports & driver logs (gitignored)
```

## Features

### Health Check & Audit Reporting (`modules/HealthCheck.ps1`)
- **`Export-HealthReport`**: Aggregates all system, disk, SMART, network, and 24h event log diagnostics into a clean, print-friendly HTML audit report with color-coded `OK` / `WARNING` / `CRITICAL` badges.
- **`Get-DiskHealth`**: Monitors mounted volumes and flags usage thresholds (`WARNING` >=80%, `CRITICAL` >=90%).
- **`Get-SystemSummary`**: Collects hostname, OS, CPU, RAM usage/status, and uptime via CIM (`Get-CimInstance`).
- **`Get-PhysicalDiskHealth`**: Reads physical drive model, bus/media type (NVMe/SATA), and SMART health status.
- **`Get-CriticalEvents`**: Filters Windows `System` and `Application` logs via `Get-WinEvent -FilterHashtable` for Critical/Error events in the last 24 hours.

### Network & DNS Tools (`modules/NetworkTools.ps1`)
- **`Test-NetworkHealth`**: 3-layer Helpdesk check (Gateway → Internet IP latency → DNS resolution) with automated root-cause classification (`NO LOCAL NETWORK`, `NO INTERNET`, `DNS ISSUE`, `OK`).
- **`Measure-DnsSpeed`**: Benchmarks Cloudflare, Google, Quad9, and OpenDNS with a warm-up query and 3-query averaging.
- **`Set-FastestDns` / `Reset-DnsToDhcp`**: Applies the fastest Primary/Secondary DNS to the active internet adapter (Admin-checked, flushes DNS cache) with one-command DHCP rollback.

### Provisioning (`modules/Provisioning.ps1`)
- **`Get-MissingDrivers`**: Detects connected PnP devices with missing/broken drivers, extracts Hardware IDs (`DEVPKEY_Device_HardwareIds`), generates official Microsoft Update Catalog links, and logs them to `reports/missing-drivers.txt`.
- **`Install-StandardApps`**: Installs standard apps silently from `config/apps.json` via `winget`, including a safe `-DryRun` preview mode.

## Real-World Engineering Notes & Edge Cases Handled
- **DNS Benchmark Stability**: Added a cold-start warm-up query and 3-query average after observing single-packet jitter and first-query resolver overhead during live tests.
- **Accurate Adapter Selection**: Identifies the active internet NIC via the lowest-metric `0.0.0.0/0` route instead of `Get-NetAdapter` to avoid modifying VPN or virtual (VM) adapters.
- **Driverless Device Fallback**: Verified by uninstalling a real Intel Bluetooth driver; added `"Unknown Device"` fallbacks because Windows returns empty `FriendlyName`/`Class` fields for uninstalled hardware.
- **Multi-PC Deployment Testing**: Tested across two separate Windows 11 machines, handling ExecutionPolicy and Mark of the Web (`Unblock-File`) via `Start-WinOps.bat`.