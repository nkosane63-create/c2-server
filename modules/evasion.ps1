function Test-Sandbox {
    $redFlags = 0
    
    # Check uptime (sandboxes have low uptime)
    $uptime = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
    $uptimeMinutes = (New-TimeSpan -Start $uptime -End (Get-Date)).TotalMinutes
    
    if ($uptimeMinutes -lt 30) {
        Write-Host "[!] Low uptime: $uptimeMinutes minutes" -ForegroundColor Yellow
        $redFlags++
    }
    
    # Check RAM (sandboxes often have less)
    $totalRAM = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
    
    if ($totalRAM -lt 2) {
        Write-Host "[!] Low RAM: $totalRAM GB" -ForegroundColor Yellow
        $redFlags++
    }
    
    # Check disk size
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $diskSizeGB = [math]::Round($disk.Size / 1GB, 2)
    
    if ($diskSizeGB -lt 20) {
        Write-Host "[!] Small disk: $diskSizeGB GB" -ForegroundColor Yellow
        $redFlags++
    }
    
    # Check for analysis tools
    $tools = @("ProcessHacker", "Procmon", "Wireshark", "x64dbg", "ollydbg", "ImmunityDebugger", "Fiddler", "Charles")
    $processes = Get-Process | Select-Object -ExpandProperty Name
    
    foreach ($tool in $tools) {
        if ($processes -contains $tool) {
            Write-Host "[!] Analysis tool detected: $tool" -ForegroundColor Red
            $redFlags += 3  # Heavy penalty for analysis tools
        }
    }
    
    return ($redFlags -ge 3)  # Return true if suspicious
}
