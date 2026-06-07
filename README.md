**How to install:**



if (!(Test-Path $PROFILE)) { New-Item -Type File -Path $PROFILE -Force } ; curl -L -o $PROFILE "https://raw.githubusercontent.com/BorisKhalfin/powershell-profile/main/Microsoft.PowerShell_profile.ps1"
