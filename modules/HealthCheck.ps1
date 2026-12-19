function Get-DiskHealth{
    param(
        [float]$WarningPercent = 80,
        [float]$CriticalPercent = 90
    )

     $volumes = Get-Volume

    $results = foreach($vol in $volumes){
        if(-not $vol.DriveLetter -or $vol.Size -le 0) {continue}
        $totalGB = $vol.Size / 1GB
        $freeGB = $vol.SizeRemaining / 1GB
        $usedGB = $totalGB - $freeGB
        $usedPercent = ($usedGB / $totalGB) * 100
       if($usedPercent -ge $CriticalPercent) {$status= "CRITICAL"}
       elseif($usedPercent -ge $WarningPercent) {$status= "WARNING"}
       else {$status= "OK"}
       [PSCustomObject]@{
        Drive = $vol.DriveLetter
        TotalGB = [math]::Round($totalGB,2)
        FreeGB = [math]::Round($freeGB , 2)
        'Used (%)' = [math]::Round($usedPercent,2) 
        Status = $status
       }
    }
    return $results
}

function Get-SystemSummary{
    [int]$WarningPercent = 80
    [int]$CriticalPercent = 90
    $os = Get-CimInstance Win32_OperatingSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1

    $totalRAM = ($os.TotalVisibleMemorySize * 1KB) / 1GB
    $freeRAM = ($os.FreePhysicalMemory * 1KB) / 1GB
    $usedRAM = $totalRAM - $freeRAM
    $ramUsedPercent = ($usedRAM / $totalRAM) * 100

     if($ramUsedPercent -ge $CriticalPercent) {$status= "CRITICAL"}
       elseif($ramUsedPercent -ge $WarningPercent) {$status= "WARNING"}
       else {$status= "OK"}

    $uptime = (Get-Date) - $os.LastBootUpTime
    $uptimeText = "$($uptime.Days)d $($uptime.Hours)h $($uptime.Minutes)m"
    
    return [PSCustomObject]@{
        ComputerName = $os.CSName
        OS = $os.Caption
        CPU = $cpu.Name.Trim()
        TotalRAM_GB = [math]::Round($totalRAM,2)
        FreeRAM_GB = [math]::Round($freeRAM,2)
        'RAMUsed (%)' = [math]::Round($ramUsedPercent,2)
        Uptime = $uptimeText
        RAMStatus = $status
    }
    


}  

function Get-PhysicalDiskHealth {
    $disks = Get-PhysicalDisk
    $results = foreach ($disk in $disks){
        [PSCustomObject]@{
            Model = $disk.FriendlyName
            Type = $disk.MediaType
            Bus = $disk.BusType
            SizeGB = [math]::Round(($disk.Size/1GB),2)
            Health = $disk.HealthStatus
            Status = $disk.OperationalStatus
        }
    }   
    return $results
    
}

function Get-CriticalEvents {
   param(
    [int]$Hours = 24,
    [int]$MaxEvents = 15
   )
   $since =(Get-Date).AddHours(-$Hours)

   try {
    $events = Get-WinEvent -FilterHashtable @{
        LogName = @("System", "Application")
        Level = @(1,2)
        StartTime = $since
    } -MaxEvents $MaxEvents -ErrorAction Stop
   }
   catch {
        Write-Host "No Critical/Error events found in the last $Hours hours." -ForegroundColor Green
        return
   }
   $results = foreach ($e in $events) {
    $msg = "No message"
    if($e.Message){ $msg = ( $e.Message -replace "\r?\n", " ").Trim()}
    if($msg.Length -gt 80) { $msg = $msg.Substring(0,80)+ "..."}

    [PSCustomObject]@{
        Time = $e.TimeCreated.ToString("yyyy-MM-dd HH:mm")
        Log = $e.LogName
        Level = $e.LevelDisplayName
        Source = $e.ProviderName
        EventID = $e.Id
        Message = $msg

    }

   }
   return $results
}

function Export-HealthReport {
    Write-Host "Collecting system diagnostics..." -ForegroundColor Cyan

    $sysHtml = Get-SystemSummary | ConvertTo-Html -As List -Fragment | Out-String
    $diskHtml = Get-DiskHealth | ConvertTo-Html -As Table -Fragment | Out-String
    $physHtml = Get-PhysicalDiskHealth | ConvertTo-Html -As Table -Fragment | Out-String

    $netHtml = "<p>NetworkTools module not loaded.</p>"
    if(Get-Command Test-NetworkHealth - -ErrorAction SilentlyContinue){
        $netHtml = Test-NetworkHealth | ConvertTo-Html -As List -Fragment | Out-String
    }

    $events = Get-CriticalEvents
    $evHtml = if ($events) { $events | ConvertTo-Html -As Table -Fragment | Out-String }
    else {
        "<p class='ok'> No Critical/Error events in the last 24 hours. </p>"
    }

    $now = Get-Date -Format "yyyy-MM-dd HH:mm"
    $html = @"
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>WinOps Report - $env:COMPUTERNAME</title>
<style>
  body { font-family: -apple-system, "Segoe UI", Arial, sans-serif; background: #f4f5f7; color: #1f2328; margin: 0; padding: 28px; }
  .sheet { max-width: 980px; margin: 0 auto; background: #ffffff; border: 1px solid #d0d7de; padding: 32px 36px; }
  .header { border-bottom: 2px solid #1f2328; padding-bottom: 12px; margin-bottom: 24px; display: flex; justify-content: space-between; align-items: baseline; }
  h1 { font-size: 20px; margin: 0; }
  .meta { font-family: Consolas, monospace; font-size: 12px; color: #57606a; }
  h2 { font-size: 12px; text-transform: uppercase; letter-spacing: 0.8px; color: #57606a; margin: 26px 0 8px; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; }
  th, td { text-align: left; padding: 8px 10px; border: 1px solid #d8dee4; }
  th { background: #f6f8fa; font-weight: 600; color: #24292f; }
  td { font-family: Consolas, "Segoe UI", monospace; font-size: 12.5px; }
  .badge { display: inline-block; padding: 2px 7px; font-size: 11px; font-weight: 700; border-radius: 3px; }
  .ok   { background: #dafbe1; color: #116329; }
  .warn { background: #fff8c5; color: #9a6700; }
  .crit { background: #ffebe9; color: #cf222e; }
</style>
</head>
<body>
<div class="sheet">
  <div class="header">
    <h1>WinOps-Toolkit-by-YBH // System Audit Report</h1>
    <div class="meta">HOST: $env:COMPUTERNAME | $now</div>
  </div>
  <h2>System &amp; RAM Summary</h2>
  $sysHtml
  <h2>Disk Space Health</h2>
  $diskHtml
  <h2>Physical Disk (SMART)</h2>
  $physHtml
  <h2>Network &amp; DNS Diagnostics</h2>
  $netHtml
  <h2>Critical &amp; Error Events (Last 24h)</h2>
  $evHtml
</div>
</body>
</html>
"@
    $html = $html -replace '<td>OK</td>',       '<td><span class="badge ok">OK</span></td>'
    $html = $html -replace '<td>Healthy</td>',  '<td><span class="badge ok">Healthy</span></td>'
    $html = $html -replace '<td>WARNING</td>',  '<td><span class="badge warn">WARNING</span></td>'
    $html = $html -replace '<td>CRITICAL</td>', '<td><span class="badge crit">CRITICAL</span></td>'
    $html = $html -replace '<td>FAILED</td>',   '<td><span class="badge crit">FAILED</span></td>'

$reportDir = Join-Path $PSScriptRoot "..\reports"
if (-not (Test-Path $reportDir)) { New-ıtem -ItemType Directory -Path $reportDir | Out-Null }
$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$reportPath = Join-Path $reportDir "HealthReport-$env:COMPUTERNAME-$stamp.html"

$html | Out-File -FilePath $reportPath -Encoding utf8
Write-Host "SUCCESS: Report saved to $reportPath" -ForegroundColor Green
Start-Process $reportPath 
}

Get-SystemSummary | Format-List
Get-DiskHealth | Format-Table -AutoSize