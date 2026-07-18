# create-ad-objects.ps1
# Runs on DC01 after the domain is live. Builds baseline OU/user/group structure.

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$base = "DC=redlab,DC=local"
$pw   = ConvertTo-SecureString "P@ssw0rd2024!" -AsPlainText -Force

Write-Host "[*] Creating OUs..."
foreach ($ou in @("RedLab-Users","RedLab-Servers","RedLab-Computers")) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou -Path $base -ProtectedFromAccidentalDeletion $false
    }
}
$usersOU = "OU=RedLab-Users,$base"

Write-Host "[*] Creating standard users..."
New-ADUser -Name "John Doe" -SamAccountName "jdoe" -UserPrincipalName "jdoe@redlab.local" `
  -Path $usersOU -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $false

New-ADUser -Name "Alice Smith" -SamAccountName "asmith" -UserPrincipalName "asmith@redlab.local" `
  -Path $usersOU -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $false

Write-Host "[*] Granting asmith Domain Admin (simulated IT admin account)..."
Add-ADGroupMember -Identity "Domain Admins" -Members "asmith"

Write-Host "[*] Done. Users: jdoe (standard), asmith (domain admin)."
