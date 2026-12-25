# Project walkthrough

This walkthrough turns the lab evidence into a repeatable story: build an identity foundation, test authentication controls without enforcing them, inspect privileged-access lifecycle events, and describe a workload identity pattern in Bicep.

## 1. Prepare a safe lab

Use a dedicated non-production Microsoft Entra tenant and Azure subscription. Install PowerShell 7, Azure CLI with the Bicep extension, and the Microsoft Graph PowerShell modules required by the script being run. Sign in with an appropriately scoped lab administrator account.

Before any write operation, confirm the active tenant and subscription:

```powershell
Get-MgContext | Select-Object TenantId, Account, Scopes
az account show --query "{subscription:name, tenant:tenantId}" --output table
```

Use your own lab domain, tenant ID, and group IDs as parameters. Do not copy values from screenshots or from another tenant.

## 2. Establish the identity baseline

Create test users and security groups, then add memberships. The provisioning scripts are idempotent for existing users/groups and support PowerShell's `-WhatIf`:

```powershell
$labDomain = "your-lab-domain.onmicrosoft.com"

.\scripts\entra\New-LabUsers.ps1 -Domain $labDomain -WhatIf
.\scripts\entra\New-LabGroups.ps1 -WhatIf
.\scripts\entra\Add-LabGroupMembers.ps1 -Domain $labDomain -WhatIf
.\tests\Test-EntraIdentity.ps1 -Domain $labDomain
```

After reviewing the preview and confirming the tenant, rerun without `-WhatIf`. The user-provisioning script generates temporary passwords; handle them as credentials and store them only in an approved password manager. Never save them in command history, logs, screenshots, or source control.

The security groups organize identities. Group membership alone does not grant an Entra directory role or Azure resource access. Review the [identity access matrix](security/identity-access-matrix.md) before assigning permissions.

## 3. Evaluate MFA and legacy-authentication policy

Check tenant licensing and existing baseline controls before attempting Conditional Access. The project notes record both a licensing assessment and separate report-only policy tests; licensing and permissions can change, so verify them in the target tenant.

Create the pilot group and preview its membership operation:

```powershell
.\scripts\entra\New-EntraMfaPilotGroup.ps1 `
  -ExpectedTenantId "<your-tenant-guid>" `
  -WhatIf

.\scripts\entra\Add-EntraMfaPilotGroupMembers.ps1 `
  -Domain $labDomain `
  -ExpectedTenantId "<your-tenant-guid>" `
  -WhatIf
```

The policy scripts require explicit tenant/group IDs and use report-only behavior in their policy definitions:

```powershell
.\scripts\entra\New-EntraMfaPilotPolicy.ps1 `
  -ExpectedTenantId "<your-tenant-guid>" `
  -PilotGroupId "<your-mfa-pilot-group-guid>" `
  -WhatIf

.\scripts\entra\New-EntraLegacyAuthBlockPolicy.ps1 `
  -ExpectedTenantId "<your-tenant-guid>" `
  -PilotGroupId "<your-mfa-pilot-group-guid>" `
  -EmergencyGroupId "<your-emergency-access-group-guid>" `
  -WhatIf
```

Review the policy's included and excluded users/groups, sign-in impact, licensing, and emergency-access strategy before any future enforcement decision. The screenshots show report-only evaluation; they do not prove MFA or legacy-authentication blocking was enforced. The reports also note that no matching legacy-authentication sign-in was found in the records reviewed, so effectiveness against an actual legacy sign-in remains unproven.

## 4. Review privileged access

The PIM evidence records a time-bounded Security Reader activation, successful activation/expiry audit events, and a post-expiry check. The learning point is to validate the full lifecycle—eligibility, activation, expiry, and audit trail—not just the initial role grant. See the [PIM report](security/privileged-identity-management.md).

## 5. Build and review the Azure workload pattern

The Bicep templates describe a virtual network, Linux VM with SSH-key authentication, system-assigned managed identity, Key Vault, and a scoped Key Vault Secrets User assignment. Compile templates before considering deployment:

```powershell
az bicep build --file .\bicep\main.bicep
az bicep build --file .\bicep\modules\network.bicep
```

Review resource names, region, network rules, image version, role scope, and costs in the target environment. A compiled template is not a deployed resource. The managed identity demo script requires explicit resource group, VM, vault, and secret names; it checks that a secret value was returned without printing the value or access token.

## 6. Validate and communicate results

Use the [evidence index](evidence/README.md) alongside the security reports. For each screenshot, distinguish an executed change from a WhatIf preview, a policy configuration from enforcement, and a template build from a deployment. Redact tenant identifiers, user identities, subscription/resource IDs, and credential material before sharing evidence.

## Further practice

- Add focused automated tests for script inputs and policy payload construction.
- Test Conditional Access in report-only mode against representative sign-ins before considering enforcement.
- Add deployment what-if review and resource cleanup guidance for the Bicep stack.
- Extend the workload demo with a documented secret-seeding procedure and a repeatable integration test.
