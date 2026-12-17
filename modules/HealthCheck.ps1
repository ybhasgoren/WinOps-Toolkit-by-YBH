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

Get-SystemSummary | Format-List
Get-DiskHealth | Format-Table -AutoSize