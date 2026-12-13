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
Get-DiskHealth | Format-Table -AutoSize