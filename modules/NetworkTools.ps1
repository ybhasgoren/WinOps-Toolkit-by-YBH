function Test-NetworkHealth{
    $internetTarget = "1.1.1.1"
    $dnsTarget = "google.com"

    $gateway = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1 ).NextHop

    try {
        Test-Connection -ComputerName $gateway -Count 1 -ErrorAction Stop | Out-Null
        $gatewayStatus = "OK"
    }
    catch {
         $gatewayStatus = "FAILED"
    }
    try {
        $ping = Test-Connection -ComputerName $InternetTarget -Count 1 -ErrorAction Stop 
        $internetStatus = "OK"
        $latency = $ping.ResponseTime
    }
    catch {
        $internetStatus = "FAILED"
        $latency = $null
    }
    try {
        Resolve-DnsName -Name $DnsTarget -Type A -ErrorAction Stop | Out-Null
        $dnsStatus = "OK"
    }
    catch {
        $dnsStatus = "FAILED"
    }

    if ($gatewayStatus -ne "OK") {
        $overallStatus = "NO LOCAL NETWORK"
    }
    elseif ($internetStatus -ne "OK") {
        $overallStatus = "NO INTERNET"
    }
    elseif ($dnsStatus -ne "OK") {
        $overallStatus = "DNS ISSUE"
    }
    else {
        $overallStatus = "OK"
    }

    return [PSCustomObject]@{
        Gateway = $gateway
        GatewayStatus = $gatewayStatus
        InternetTarget = $internetTarget
        InternetStatus = $internetStatus
        Latency_ms = $latency
        DnsTarget = $dnsTarget
        DnsStatus = $dnsStatus
        OverallStatus = $overallStatus
    }

  
}

function Measure-DnsSpeed {
        $dnsServers = @(
            [PSCustomObject]@{ Name = "CloudFlare"; IP = "1.1.1.1"; Secondary = "1.0.0.1"}
            [PSCustomObject]@{ Name = "Google"; IP = "8.8.8.8"; Secondary = "8.8.4.4"}
            [PSCustomObject]@{ Name = "Quad9"; IP = "9.9.9.9"; Secondary = "149.112.112.112"}
            [PSCustomObject]@{ Name = "OpenDNS"; IP = "208.67.222.222"; Secondary = "208.67.220.220"}
        )
        Resolve-DnsName -Name "google.com" -DnsOnly -ErrorAction SilentlyContinue | Out-Null
        $results = foreach ($dns in $dnsServers){
           try {
            $attempts = 3
            $totalMs = 0
            for ($i = 1; $i -le $attempts; $i++) {
                $time = Measure-Command {
                    Resolve-DnsName -Name "google.com" -Server $dns.IP -DnsOnly -ErrorAction Stop | Out-Null
                }
                $totalMs += $time.TotalMilliseconds
            }
            $ms = [math]::Round(($totalMs / $attempts),2)
            $status = "OK"
           }
           catch {
            $ms = 9999
            $status = "FAILED"
           } 
           [PSCustomObject]@{
            Name = $dns.Name
            IP = $dns.IP
            Secondary = $dns.Secondary
            Response_ms = $ms
            Status = $status
           }
        }
        return ($results | Sort-Object Response_ms)
       
}

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Set-FastestDns {
    if(-not (Test-IsAdmin)){
        Write-Host "ERROR: Administrator privileges required." -ForegroundColor Red
        return
    }

    $interfaceIndex = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1).interfaceIndex
    if(-not $interfaceIndex){ Write-Host "ERROR: No active adapter." -ForegroundColor Red; return}
    $adapter = Get-NetAdapter -InterfaceIndex $interfaceIndex

    $results = Measure-DnsSpeed
    $results | Format-Table -AutoSize | Out-Host
    $best = $results | Where-Object {$_.Status -eq "OK"} | Select-Object -First 1
    if(-not $best){ Write-Host "ERROR: No Reachable DNS." -ForegroundColor Red; return}

    Set-DnsClientServerAddress -InterfaceIndex $interfaceIndex -ServerAddresses @($best.IP, $best.Secondary)
    Clear-DnsClientCache
    Write-Host "SUCCESS: $($best.Name) ($($best.IP)) applied to '$($adapter.Name)'"  -ForegroundColor Green

}

function Reset-DnsToDhcp {
    if(-not (Test-IsAdmin)) { Write-Host "ERROR: Administrator privileges required."  -ForegroundColor Red; return}
    $interfaceIndex = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1).InterfaceIndex
    $adapter = Get-NetAdapter -InterfaceIndex $interfaceIndex

    Set-DnsClientServerAddress -InterfaceIndex $interfaceIndex -ResetServerAddresses
    Clear-DnsClientCache
    Write-Host "SUCCESS: DNS reset to DHCP on '$($adapter.Name)'" -ForegroundColor Green
}
