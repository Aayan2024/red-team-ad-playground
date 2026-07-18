# dc-promote.ps1
# Runs on DC01: installs AD DS role and promotes the box to a new forest.
# NOTE: lab credentials only. Never reuse these passwords anywhere real.

$ErrorActionPreference = "Stop"

Write-Host "[*] Installing AD DS role..."
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

Write-Host "[*] Promoting to new forest redlab.local ..."
Import-Module ADDSDeployment

$safeModePwd = ConvertTo-SecureString "DSRM-P@ssw0rd2024!" -AsPlainText -Force

Install-ADDSForest `
  -DomainName "redlab.local" `
  -DomainNetbiosName "REDLAB" `
  -SafeModeAdministratorPassword $safeModePwd `
  -InstallDns:$true `
  -DatabasePath "C:\Windows\NTDS" `
  -SysvolPath "C:\Windows\SYSVOL" `
  -LogPath "C:\Windows\NTDS" `
  -NoRebootOnCompletion:$false `
  -Force:$true
