# Azure Identity and Cloud Security Lab

I built this lab to explore how identity controls and Azure infrastructure fit together: automate repeatable identity tasks, test access policies safely, and use infrastructure as code to give a workload only the access it needs.

It is a hands-on learning project, not a production deployment. The repository combines Microsoft Graph PowerShell, Azure CLI, Bicep, and written security analysis.

## What I explored

- **Identity lifecycle:** create lab users and security groups, manage group membership, and validate assignments with Microsoft Graph.
- **Authentication safeguards:** assess Security Defaults and Conditional Access licensing, then create MFA and legacy-authentication policies in report-only mode for evaluation.
- **Privileged access:** review PIM activation and expiry audit events, focusing on time-bound access rather than standing privilege.
- **Azure access and workload identity:** document least-privilege RBAC decisions and define a system-assigned managed identity with a Key Vault role assignment in Bicep.
- **Safe automation:** use `-WhatIf` where supported, check the active tenant before identity-policy changes, and keep tenant-specific IDs and domains as runtime inputs.

## Start here

- [Project walkthrough](docs/project-walkthrough.md) — the workflow, commands, safety notes, and what the evidence does and does not establish.
- [Evidence index](docs/evidence/README.md) — curated, redacted screenshots arranged by project phase.
- [Security reports](docs/security/) — design decisions and validation notes:
  - [Conditional Access and MFA](docs/security/conditional-access-and-mfa.md)
  - [Identity access matrix](docs/security/identity-access-matrix.md)
  - [Privileged Identity Management](docs/security/privileged-identity-management.md)
  - [Role-based access control](docs/security/role-based-access-control.md)

## Repository map

| Path | Purpose |
|---|---|
| `scripts/entra/` | Microsoft Graph PowerShell identity and policy tasks |
| `scripts/azure/` | Managed identity and Key Vault validation demo |
| `bicep/` | Network, Linux VM, managed identity, and Key Vault templates |
| `docs/security/` | Security decisions and findings |
| `docs/evidence/` | Public-safe screenshot evidence |
| `tests/` | Identity validation script |

## Evidence-led status

The screenshots and reports record successful lab operations for user/group provisioning, group membership, Conditional Access policy creation and evaluation, PIM role activity, and Bicep compilation. The MFA and legacy-authentication Conditional Access policies are shown in **report-only** mode; the evidence does not show them enforcing access decisions. Some report notes describe a Reader role assignment and a managed identity/Key Vault test; those are lab observations, not proof of a production control or a repeatable deployment from every template.

The repository does not include evidence of a complete production monitoring rollout, Sentinel integration, or a full end-to-end deployment pipeline. I keep those as future learning goals rather than presenting them as finished work.

## Technology

Microsoft Entra ID · Microsoft Graph PowerShell · Azure CLI · Bicep · PowerShell · Git

## Safety

Use a dedicated non-production tenant and disposable resources. Review every target tenant and subscription before running a write operation; use `-WhatIf` first where available. Never commit passwords, tokens, private keys, tenant-specific identifiers, or unredacted portal screenshots. See the [walkthrough](docs/project-walkthrough.md) for prerequisites and execution guidance.
