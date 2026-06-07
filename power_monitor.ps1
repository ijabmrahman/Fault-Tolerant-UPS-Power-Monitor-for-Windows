# --- CONFIGURATION ---
$TapoIP = "192.168.x.x"       # Replace with your Smart Plug's reserved IP
$RouterIP = "192.168.x.x"     # Replace with your Router's IP (Default Gateway)
$PingInterval = 15          
$MaxFailures = 6            
$PromptTimeout = 120        # How many seconds to wait for your answer before auto-shutting down
# ---------------------

$FailureCount = 0
$MuteUntil = (Get-Date).AddSeconds(-1) 

Write-Host "Starting Advanced Power Monitor targeting $TapoIP..." -ForegroundColor Green

while ($true) {
    # Ping the Smart Plug
    $TapoStatus = Test-Connection -ComputerName $TapoIP -Count 1 -Quiet -ErrorAction SilentlyContinue

    if ($TapoStatus) {
        if ($FailureCount -gt 0) {
            Write-Host "[P$(Get-Date -Format 'HH:mm:ss7)] Power restored! Resetting counters and unmuting alarms." -ForegroundColor Green
            $FailureCount = 0
            $MuteUntil = (Get-Date).AddSeconds(-1) # Instantly cancel the 5-minute mute if power returns
        }
    } else {
        # Check router as a sanity check
        $RouterStatus = Test-Connection -ComputerName $RouterIP -Count 1 -Quiet -ErrorAction SilentlyContinue
        
        if (-not $RouterStatus) {
            Write-Host "[$((Get-Date -Format 'HH:mm:ss'))] PC lost network connection. Ignoring Smart Plug failure." -ForegroundColor Cyan
        } else {
            $FailureCount++
            Write-Host "[$((Get-Date -Format 'HH:mm:ss'))] Smart Plug offline. (Failure $FailureCount/$MaxFailures)" -ForegroundColor Yellow
            
            if ($FailureCount -ge $MaxFailures) {
                
                # Check if alarms are currently muted by you clicking "No"
                if ((Get-Date) -ge $MuteUntil) {
                    Write-Host "[$((Get-Date -Format 'HH:mm:ss'))] Triggering Interactive Prompt..." -ForegroundColor Red
                    
                    $wshell = New-Object -ComObject Wscript.Shell
                    $PopupMode = 4 + 48 + 4096 
                    $Message = "CRITICAL: Power outage confirmed.`n`tDo you want to shut down the PC now?`n`n(If you do not respond in $PromptTimeout seconds, the PC will shut down automatically.)"
                    
                    $Result = $wshell.Popup($Message, $PromptTimeout, "Workstation Power Alert", $PopupMode)
                    
                    if ($Result -eq 6 -or $Result -eq -1) {
                        Write-Host "Executing Shutdown..." -ForegroundColor Red
                        shutdown /s /t 0 /c "Power outage confirmed. Shutting down workstation."
                        break
                    } else {
                        Write-Host "Shutdown aborted. Muting prompts for 5 minutes. (Still monitoring power in background)" -ForegroundColor Cyan
                        $FailureCount = $MaxFailures # Lock the failure count at the threshold
                        $MuteUntil = (Get-Date).AddMinutes(5) # Mute the pop-up for 5 minutes
                    }
                } else {
                    # We are in the 5-minute mute window. Do not show the pop-up, just keep running.
                    $Remaining = [math]::Round(($MuteUntil - (Get-Date)).TotalSeconds)
                    Write-Host "[$((Get-Date -Format 'HH:mm:ss'))] Outage ongoing, prompts muted for $Remaining more seconds." -ForegroundColor DarkGray
                }
            }
        }
    }
    Start-Sleep -Seconds $PingInterval
}