# WinOps-Toolkit

A modular PowerShell toolkit for Windows workstation diagnostics, network troubleshooting, and initial setup automation.

Inspired by repetitive PC setup, maintenance, and troubleshooting workflows from campus IT support operations.

## Current Features
- **Disk Space Health Check (`Get-DiskHealth`)**: Scans mounted volumes, calculates total/free space and usage percentage, and flags drives as `OK`, `WARNING` (>=80%), or `CRITICAL` (>=90%).

## Usage
```powershell
.\modules\HealthCheck.ps1
```

## Roadmap
- [x] Disk space health check (`Get-DiskHealth`)
- [X] Physical disk SMART status & System/RAM summary
- [ ] Network & DNS diagnostics + Fast DNS switcher with rollback
- [ ] Automated provisioning (`winget` app setup + missing driver Hardware ID lookup)
- [ ] HTML health report generator