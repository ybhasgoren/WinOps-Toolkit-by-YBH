function Get-MissingDrivers {
  $broken = Get-PnpDevice | Where-Object {$_.Present -eq $true -and $_.Status -ne "OK"}

  if(-not $broken) {
    Write-Host "OK: All connected devices have working drivers." -ForegroundColor Green
    return
  }
  $results = foreach ($dev in $broken) {
    $hwProp = Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName "DEVPKEY_Device_HardwareIds" -ErrorAction SilentlyContinue
    $hwId = if ($hwProp.Data) {$hwProp.Data[0]} else {$dev.InstanceId}
    $url = "https://www.catalog.update.microsoft.com/Search.aspx?q=$([uri]::EscapeDataString($hwId))"

    [PSCustomObject]@{
        Device = if ($dev.FriendlyName) { $dev.FriendlyName } else { "Unknown Device" }
        Class  = if ($dev.Class) { $dev.Class } else { "Unknown" }
        Status = $dev.Status
        HardwareID = $hwId
        CatalogURL = $url   
    }
  }
  $logDir = Join-Path $PSScriptRoot "..\reports"
  if (-not (Test-Path $logDir)) {New-Item -ItemType Directory -Path $logDir | Out-Null}
  $logPath = Join-Path $logDir "missing-drivers.txt"
  $results | Format-List | Out-File -FilePath $logPath -Encoding utf8
  Write-Host "Saved missing driver links to: $logPath" -ForegroundColor Yellow

  return $results
}

function Install-StandardApps{
    param(
        [switch]$DryRun
    )

    if(-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: winget is not installed on this system." -ForegroundColor Red
        return
    }
    $configPath = Join-Path $PSScriptRoot "..\config\apps.json"
    if (-not(Test-Path $configPath)) {
        Write-Host "ERROR: Config file not found at $configPath" -ForegroundColor Red
        return
    }
    $apps = Get-Content -Path $configPath -Raw | ConvertFrom-Json

    foreach($app in $apps){
        if($DryRun){
            Write-Host "[DRY RUN] Would install: $($app.Name) ($($app.Id))" -ForegroundColor Cyan
            continue
        }

        Write-Host "Installing $($app.Name)..." -ForegroundColor Yellow
        winget install --id $app.Id -e --silent --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -eq 0) 
        {
           Write-Host "OK: $($app.Name) installed." -ForegroundColor Green
        }
        else {
            Write-Host "WARN: $($app.Name) exited with code $LASTEXITCODE (may already be installed)." -ForegroundColor DarkYellow

        }
    }
}
