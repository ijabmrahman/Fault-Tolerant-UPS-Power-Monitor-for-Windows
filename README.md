# Fault-Tolerant UPS Power Monitor

A lightweight, resilient Windows background service that utilizes a standard Wi-Fi smart plug to detect main power outages, intelligently monitor UPS battery state, and safely shut down a workstation. 

## 🦱 The Problem
Standard smart home apps rely on cloud polling, introducing a 5 to 15-minute delay before notifying users of a power outage. For a remote-controlled workstation running on a UPS, this delay often results in abrupt power loss and data corruption before the system can be safely shut down.

## ⚙️ System Modelling & Control Logic
This script bypasses cloud polling entirely by running locally on the workstation. It operates on a continuous loop with built-in redundancy to prevent false positives:

* **Primary Sensor:** Pings a locally networked smart plug (plugged into a non-inverter/non-UPS wall outlet) every 15 seconds.
* **Network Redundancy (Sanity Check):** If the plug fails to respond, the script immediately pings the Default Gateway (Router). This ensures a dropped Wi-Fi connection isn't falsely registered as a power outage.
* **Threshold Verification:** Requires 6 consecutive failures (90 seconds) to confirm a true localized blackout, filtering out temporary IoT reboots or network hiccups.
* **State Recovery:** If power is restored during the 90-second confirmation window, the system gracefully resets its counters to baseline.
* **User-in-the-Loop Muting:** Triggers a system-modal, front-facing interactive prompt before execution. The user can abort the shutdown and mute alarms for 5 minutes, while the system continues silent background monitoring.

## 𝆺𝅥𝅯 Installation & Usage

1. **Assign a Static IP:** Lock your smart plug to a static IP in your router's DHCP/LAN settings.
2. **Configure Script:** Open `power_monitor.ps1` and input your Smart Plug IP and Router IP in the configuration block.
3. **Automate:** * Open Windows Task Scheduler.
   * Create a new Basic Task triggered at user logon.
   * Set the action to start `wscript.exe` with the argument pointing to `invisible_launcher.vbs`.
   * *Crucial:* In the task properties, ensure **"Run only when user is logged on"** is selected so the interactive pop-up can successfully break through to the UI layer.

## ️ Files Included
* `power_monitor.ps1`: The core control logic and monitoring loop.
* `invisible_launcher.vbs`: A VBScript wrapper that executes the PowerShell monitor entirely in the background, preventing accidental termination via taskbar UI.