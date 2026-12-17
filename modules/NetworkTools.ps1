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
  Test-NetworkHealth | Format-List