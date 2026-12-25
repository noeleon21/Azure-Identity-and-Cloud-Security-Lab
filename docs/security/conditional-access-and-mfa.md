# Microsoft Entra ID — Conditional Access and MFA

## 1. Objective

Evaluate Microsoft Entra ID authentication security and understand how MFA and Conditional Access protect enterprise identities.

## 2. Tenant Licensing Assessment

The tenant currently has no paid licence SKUs available.

| Feature | Availability |
|---|---|
| Basic identity management | Available |
| Security Defaults | Enabled |
| Custom Conditional Access | Requires Entra ID P1 |
| Risk-based Conditional Access | Requires Entra ID P2 |

## 3. Security Defaults Assessment

Security Defaults are currently enabled in the tenant.

Security Defaults provide baseline identity protections, including MFA registration requirements, administrator MFA protection and restrictions on legacy authentication.

## 4. Security Defaults vs Conditional Access

| Capability | Security Defaults | Conditional Access |
|---|---|---|
| Baseline MFA protection | Yes | Yes |
| Custom policy conditions | No | Yes |
| Location-based access | No | Yes |
| Device-based conditions | No | Yes |
| User/group-specific policies | No | Yes |
| Risk-based policies | No | With appropriate licensing |

## 5. Security Design Decisions

- Retain Security Defaults while paid Conditional Access licensing is unavailable.
- Do not disable existing authentication protections.
- Protect administrator accounts with MFA.
- Avoid legacy authentication.
- Evaluate Conditional Access policies before implementation.
- Avoid policies that could lock out emergency administrator accounts.

## 6. Current Status

- [x] Tenant licence availability checked.
- [x] Security Defaults status checked.
- [x] Security Defaults confirmed enabled.
- [ ] Conditional Access policy design.
- [ ] MFA enforcement validation.
- [ ] Conditional Access implementation when licensing permits.

## 7. Outcome

Assessed the tenant's existing identity security configuration and identified the licensing requirements for more advanced Conditional Access controls.


### Emergency Access Account Review

**Account:** `emergency.admin@noel558.onmicrosoft.com`

**Verification results:**
- Account enabled: Yes
- Directory role: Global Administrator
- Member of MFA pilot group: No
- Password authentication: Registered
- Microsoft Authenticator: Registered (Pixel 8)
- FIDO2 passkey: Not registered

**Security observations:**
- Emergency and normal administrator accounts currently rely on Microsoft Authenticator on the same mobile device.
- This creates a shared-device dependency.
- A separate physical FIDO2 security key is recommended for stronger emergency access independence.
- Existing authentication methods must remain intact until alternative recovery methods are tested.

**Current decision:** Retain the emergency account configuration. Do not enforce Conditional Access or disable Security Defaults until emergency access safeguards have been reviewed.


## Conditional Access Baseline Review — 22 December 2026

### Current configuration

| Setting | Verified state |
|---|---|
| Security Defaults | Enabled |
| Custom Conditional Access policies | 1 |
| MFA pilot policy | Report-only |
| MFA pilot scope | SG-CA-MFA-Pilot |
| Emergency access exclusion | SG-Emergency-Access |

### Security assessment

- Security Defaults remains enabled and provides the current baseline protection.
- The custom MFA pilot policy is in report-only mode and is not enforcing access decisions.
- The emergency access group is explicitly excluded from the pilot policy.
- No Conditional Access enforcement changes have been made.

### Next actions

1. Review the intended Conditional Access baseline.
2. Assess emergency access recovery safeguards.
3. Test policies in report-only mode.
4. Only consider disabling Security Defaults after an equivalent baseline is ready and validated.


## Legacy Authentication Blocking Pilot

**Policy:** `CA-Block-Legacy-Authentication-Pilot`

**Policy ID:** `21e85314-5fd7-4b62-9e91-b047b8e58148`

### Configuration

- State: Report-only
- Included group: `SG-CA-MFA-Pilot`
- Excluded group: `SG-Emergency-Access`
- Client app types: Exchange ActiveSync and Other
- Grant control: Block

### Validation

- Policy creation successful.
- Microsoft Graph GET verification successful.
- Included and excluded groups verified.
- Legacy client app types verified.
- Block grant control verified.

### Security outcome

The policy identifies legacy authentication activity that would be blocked if enforced. No blocking has been enforced as part of this pilot.

Security Defaults remains enabled.


### Legacy Authentication Policy — Sign-in Evaluation

**Evaluation date:** 22 December 2026

#### Validation performed

- Retrieved recent sign-in records using Microsoft Graph.
- Reviewed individual Conditional Access policy evaluation results.
- Confirmed the MFA pilot policy appeared in John's sign-in evaluations.
- Searched retrieved records for `CA-Block-Legacy-Authentication-Pilot`.

#### Results

- No retrieved sign-in records contained an evaluation result for the legacy authentication policy.
- No matching legacy authentication activity was observed in the retrieved records.
- Policy configuration was independently verified through Microsoft Graph.
- The policy remains in report-only mode.

#### Conclusion

The legacy authentication blocking policy is configured correctly, but its effectiveness against an actual legacy authentication sign-in has not yet been demonstrated.

Further testing or monitoring is required before enforcement.