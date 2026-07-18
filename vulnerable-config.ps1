# vulnerable-config.ps1
# Runs on DC01. Plants a few INTENTIONAL misconfigurations so BloodHound /
# Rubeus / PowerView have something realistic to surface — mirrors the
# common findings you'd document in a real assessment report.
#
# This is deliberately weak. Keep this domain host-only and isolated.

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$base    = "DC=redlab,DC=local"
$usersOU = "OU=RedLab-Users,$base"
$svcPw   = ConvertTo-SecureString "SvcP@ss123!" -AsPlainText -Force

# --- 1) Kerberoastable service account: SPN set + weak, non-expiring pwd ---
Write-Host "[*] Creating Kerberoastable service account svc_sql..."
New-ADUser -Name "svc_sql" -SamAccountName "svc_sql" -UserPrincipalName "svc_sql@redlab.local" `
  -Path $usersOU -AccountPassword $svcPw -Enabled $true -PasswordNeverExpires $true

setspn -A MSSQLSvc/srv01.redlab.local:1433 REDLAB\svc_sql

# --- 2) AS-REP roastable account: Kerberos pre-auth disabled ---
Write-Host "[*] Creating AS-REP roastable account svc_backup..."
New-ADUser -Name "svc_backup" -SamAccountName "svc_backup" -UserPrincipalName "svc_backup@redlab.local" `
  -Path $usersOU -AccountPassword $svcPw -Enabled $true

Set-ADAccountControl -Identity "svc_backup" -DoesNotRequirePreAuth $true

# --- 3) Indirect privilege path via nested group membership ---
# jdoe -> Helpdesk -> Server Operators (Server Operators can log on to DCs
# and manage services — a classic BloodHound "shortest path to DA" finding)
Write-Host "[*] Building nested-group privilege escalation path..."
New-ADGroup -Name "Helpdesk" -GroupScope Global -GroupCategory Security -Path $usersOU
Add-ADGroupMember -Identity "Helpdesk" -Members "jdoe"
Add-ADGroupMember -Identity "Server Operators" -Members "Helpdesk"

Write-Host "[*] Vulnerable config complete:"
Write-Host "    svc_sql    -> Kerberoastable (SPN set, weak pwd, never expires)"
Write-Host "    svc_backup -> AS-REP roastable (no Kerberos preauth)"
Write-Host "    jdoe       -> Helpdesk -> Server Operators (nested privilege path)"
