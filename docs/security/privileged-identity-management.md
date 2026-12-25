### PIM Audit Monitoring and Automatic Expiry Validation

**Objective:** Validate that Microsoft Entra Privileged Identity Management records privileged role activation and automatically removes active permissions when the configured activation duration expires.

**Test account:** A non-production lab identity (personal identifiers omitted)

**Role:** Security Reader

**Eligibility period:** 30 days

**Activation duration:** 1 hour

**Audit investigation:**

Directory audit logs were retrieved using Microsoft Graph PowerShell:

```powershell
$logs = Get-MgAuditLogDirectoryAudit -Top 20
```

The following events were identified:

| Event | Result |
|---|---|
| Add member to role requested (PIM activation) | Success |
| Add member to role completed (PIM activation) | Success |
| Remove member from role (PIM activation expired) | Success |

The expiry event was further inspected.

**Verified audit details:**
- Target user: A non-production lab identity (personal identifier omitted)
- Target role: Security Reader Role
- Audit category: RoleManagement
- Audit type: `RemoveActivatedRole`
- Action type: `Revoke`
- Result: `success`
- Directory scope: `/`

The event was recorded one hour after activation.

**Validation outcome:**

The audit history confirms that the Security Reader activation expired successfully and that Entra recorded the removal of the temporary role assignment.

A separate post-expiry Graph query returned no active Security Reader assignment, while the test identity's 30-day eligibility remained present.

**Security significance:**

PIM implements Just-in-Time privileged access by limiting the duration of active role assignments. This reduces standing privilege and provides an audit trail for privileged access operations.

**Evidence:** [Redacted PIM expiry audit screenshot](../evidence/pim/pim-expiry-audit.png)
