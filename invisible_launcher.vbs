Set objShell = CreateObject("Wscript.Shell")
' IMPORTANT: Update the path below to match where you saved power_monitor.ps1 on your system.
objShell.Run "powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File ""D:\CUSTOM_ROUTINES\power_monitor.ps1"", 0, False