# member-join.ps1
# Runs on SRV01 / WS01. Points DNS at the DC and joins the redlab.local domain.
# Usage (Vagrant passes this automatically): member-join.ps1 <DC_IP>

param(
    [string]$DCIP = "192.168.56.10"
)

$ErrorActionPreference = "Stop"

Write-Host "[*] Pointing DNS at domain controller $DCIP ..."
$adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses $DCIP

Write-Host "[*] Waiting for DC to be reachable..."
$maxTries = 30
for ($i = 0; $i -lt $maxTries; $i++) {
    if (Test-Connection -ComputerName $DCIP -Count 1 -Quiet) { break }
    Start-Sleep -Seconds 10
}

Write-Host "[*] Joining domain redlab.local ..."
$cred = New-Object System.Management.Automation.PSCredential(
    "REDLAB\Administrator",
    (ConvertTo-SecureString "P@ssw0rd2024!" -AsPlainText -Force)
)

Add-Computer -DomainName "redlab.local" -Credential $cred -Restart -Force
