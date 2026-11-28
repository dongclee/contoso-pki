# Contoso Two-Tier PKI Integrated Launcher

**Version 2.3.55 | Windows AD CS | Education & Lab Automation**

A phase-driven PowerShell training launcher for building, demonstrating, verifying, and cleaning up a **two-tier Microsoft Active Directory Certificate Services (AD CS)** public key infrastructure (PKI). Learn how certificate issuance, trust chains, certificate revocation lists (CRLs), Authority Information Access (AIA), Certificate Revocation List Distribution Points (CDPs), and Online Certificate Status Protocol (OCSP) work together.

> **Lab only.** This architecture intentionally runs an online Enterprise Root CA on a domain controller. It is **not** a production PKI reference design.

<img width="1536" height="1024" alt="Contoso_Two-Tier_PKI_Integrated_Launcher" src="https://github.com/user-attachments/assets/8b5219c8-6a80-47f5-bafa-0a9a175953cc" />

## Architecture and prerequisites

| Server | Lab role | Example hostname |
|---|---|---|
| Domain Controller 1 | Online Enterprise Root CA | `CONTOSO-ROOT` |
| Domain Controller 2 | Enterprise Subordinate/Issuing CA + Online Responder | `CONTOSO-ISSUING` |
| Domain-joined member server | IIS HTTPS certificate enrollment and testing | `CONTOSO-MEMBER` |

- **At least three Windows Servers**, joined to the same AD DS domain (example: `contoso.com`). Two are domain controllers and one is a member server.
- Elevated **Windows PowerShell 5.1**, DNS resolution, time synchronization, domain administrative permissions as needed, SMB/admin shares, CA RPC, and HTTP/HTTPS connectivity.
- Use a **fresh, isolated lab**. Back up systems and verify that no existing CA, IIS, DNS, GPO, or certificate objects will be affected.
- `-Site` is a logical deployment identifier, **not** an Active Directory Site requirement.

## Highlights

- Interactive menus and `Plan`, `Order`, `RunPhase`, `Verify`, and `Status` modes.
- Root/Issuing CA setup, certificate templates, auto-enrollment, IIS HTTPS, CDP/AIA publication, CRL, and OCSP.
- OCSP **Good → Revoked** and responder-unavailable demonstrations using a dedicated demo certificate.
- Per-phase logs, JSON evidence, state tracking, recovery snapshots, and guarded cleanup.
- Cleanup order enforced across servers: **MEMBER → ISSUING → ROOT**.

## Quick start

Save the published script as `Contoso_PKI_Integrated_Launcher_v2.3.55.ps1` on **all three servers**. Run in an elevated Windows PowerShell 5.1 session. Replace the sample hostnames with your actual server names, consistently on all servers.

```powershell
$Launcher = 'C:\Lab\Contoso_PKI_Integrated_Launcher_v2.3.55.ps1'
$Lab = @{
    Site = 'NY'
    DomainFqdn = 'contoso.com'
    NameProfile = 'Generic'
    RootServer = 'CONTOSO-ROOT'
    IssuingServer = 'CONTOSO-ISSUING'
    MemberServer = 'CONTOSO-MEMBER'
}

& $Launcher @Lab -Mode Order
& $Launcher @Lab -Mode Plan -Phase 00
& $Launcher @Lab -Mode RunPhase -Phase 00
& $Launcher @Lab -Mode Verify -Phase 00
& $Launcher @Lab -Mode Status
```

Run Phase `00` on **each** server. For subsequent phases, use `Order` and `Plan` to identify the correct server and prerequisites before running `RunPhase` and `Verify`. To open the interactive menu:

```powershell
& $Launcher @Lab -Mode Interactive
```

### Selected lab phases

| Phase | Purpose |
|---|---|
| `00` | Preflight checks on all three servers |
| `10`–`90` | DNS, CA hierarchy, CDP/AIA, templates, GPO |
| `100`–`110` | Member web certificate and IIS HTTPS binding |
| `120A`–`120E` | OCSP setup, signing, and Good verification |
| `120F` | Dedicated-certificate Good/Revoked and OCSP outage demonstration |
| `130` | Revalidate Phase 120F evidence without another revocation |
| `140` | End-to-end validation on all three servers |
| `900` | Launcher-owned resource cleanup |

## Cleanup: destructive operation

**Cleanup changes/removes lab PKI, certificates/keys, IIS, DNS, AD and GPO objects.** Save evidence and obtain approval first. On each server, with the **same** `$Lab` configuration, perform the following in this exact order: **MEMBER, then ISSUING, then ROOT**.

```powershell
# Run on MEMBER first; repeat on ISSUING, then ROOT, after verifying receipts.
& $Launcher @Lab -Mode Cleanup
# Enter the exact role-specific confirmation token shown by the launcher.

# After cleanup and any required reboot, run on each server:
& $Launcher @Lab -Mode CleanupAudit
```

Do not start a new Phase `00` generation until cleanup postconditions and reboot checks pass. Cleanup is limited by the launcher's ownership records but **cannot guarantee zero residual artifacts** in every environment.

## Evidence and diagnostics

The launcher stores evidence and logs under `C:\ProgramData\ContosoPkiDemo\` and recovery data under `C:\PKI-Demo\Recovery`. Treat logs, certificates, and state files as potentially sensitive; **do not commit runtime evidence, keys, backups, or customer screenshots**.

## Safety and publication notes

- This is an **educational example**, not a Microsoft-supported deployment tool. Test against your Windows Server build and domain configuration before making changes.
- Production designs should consider an **offline Root CA**, separation of roles, protected keys/HSM, high availability, monitoring, and formal backup/recovery.
- Before public release, review the script for **residual environment-specific hostnames**, legacy compatibility constants, personal/customer identifiers, and operational assumptions. The supplied v2.3.55 sample still contains legacy-looking default hostnames and requires a final sanitization review.
- No license is asserted here. Add a `LICENSE` file only after confirming the applicable rights.
