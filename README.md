# Active Directory Red Team Lab

A self-contained, host-only AD environment for practicing enumeration and
attack-path analysis — matches the "Active Directory Red Team Lab" project
on your resume.

## Topology

| Host  | Role                | IP            |
|-------|---------------------|---------------|
| DC01  | Domain Controller   | 192.168.56.10 |
| SRV01 | Member Server       | 192.168.56.11 |
| WS01  | Workstation (Win10) | 192.168.56.12 |

Domain: `redlab.local` (NetBIOS `REDLAB`)
Network: VirtualBox host-only adapter `192.168.56.0/24` — **not bridged to
your real LAN**. Keep it isolated; the lab uses deliberately weak credentials.

## Prerequisites

- VirtualBox
- Vagrant (`vagrant --version` to confirm)
- ~16 GB free RAM, ~60 GB disk (3 VMs running concurrently)

## Build

```bash
git clone <this-folder-or-repo>
cd ad-lab
vagrant up DC01        # promotes the domain, then reboots + configures AD
vagrant up SRV01 WS01  # joins both to redlab.local
```

`vagrant up DC01` runs three provisioners in order: promote to a new forest,
reload (reboot into the domain), then create AD objects and plant the
intentional misconfigurations. Total build time is usually 20-30 minutes.

## What's in the domain

- **jdoe** — standard user
- **asmith** — Domain Admin (simulated IT admin)
- **svc_sql** — Kerberoastable: has an SPN, weak password, never expires
- **svc_backup** — AS-REP roastable: Kerberos pre-auth disabled
- **Helpdesk group** — jdoe is a member; Helpdesk is nested inside
  **Server Operators**, giving jdoe an indirect path to DC log-on rights

This mirrors the kind of findings you'd actually write up in an assessment
report, and gives BloodHound a real graph to chew on instead of an empty domain.

## Suggested workflow once it's up

1. **Recon** — run `SharpHound.exe` (from the official BloodHound repo) on
   WS01 as `jdoe`, ingest the `.zip` into BloodHound, and map the path from
   jdoe to Domain Admins.
2. **Kerberoasting** — request a TGS for `svc_sql`'s SPN and crack it offline
   with a tool like Rubeus + hashcat, since its password is intentionally weak.
3. **AS-REP roasting** — same idea against `svc_backup`, which skips pre-auth
   entirely so you don't even need valid creds to request its hash.
4. **Lateral movement / GPO abuse** — once you're comfortable with the above,
   try adding a deliberately weak GPO (e.g. a Group Policy Preference with a
   stored password) and practice both the attack and the detection side.
5. **Snapshot before you break things.** `VBoxManage snapshot <vm> take clean`
   after the build finishes so you can roll back between exercises.

I only wrote the *lab provisioning* here (infrastructure-as-code to stand up
a deliberately weak domain you own). The actual offensive tools —
BloodHound/SharpHound, Rubeus, Mimikatz, hashcat — are separate, well-known
open-source projects; grab them from their official GitHub repos rather than
random mirrors, and only ever point them at this isolated lab.

## Teardown

```bash
vagrant destroy -f
```
