# Evidence index

These are curated excerpts from the supplied lab screenshots, organized beside the reports they support. Identifiers and user details have been redacted from the public copies. The original document's screenshots were not copied wholesale because some contain temporary-password output, tenant/user identifiers, or resource details.

| Project phase | Screenshot | What it supports | Related report |
|---|---|---|---|
| Identity baseline | [Security group creation](identity/security-groups-created.png) | Creation of lab security groups; object IDs are redacted. | [Identity access matrix](../security/identity-access-matrix.md) |
| Identity baseline | [Group membership run](identity/group-membership-run.png) | Successful membership operations; user identifiers are redacted. | [Identity access matrix](../security/identity-access-matrix.md) |
| MFA pilot | [MFA pilot membership](conditional-access/mfa-pilot-membership.png) | Pilot group membership results; user identifiers are redacted. | [Conditional Access and MFA](../security/conditional-access-and-mfa.md) |
| MFA pilot | [Report-only policy creation](conditional-access/report-only-policy-created.png) | Policy creation output and report-only state; policy object ID is redacted. | [Conditional Access and MFA](../security/conditional-access-and-mfa.md) |
| MFA pilot | [Sign-in report-only evaluation](conditional-access/sign-in-report-only.png) | Portal evaluation shown in the report-only view, not enforcement. | [Conditional Access and MFA](../security/conditional-access-and-mfa.md) |
| Privileged access | [PIM audit events](pim/pim-expiry-audit.png) | Successful role activation/expiry audit event types; personal identifiers are redacted. | [PIM report](../security/privileged-identity-management.md) |
| Infrastructure as code | [Bicep compilation](infrastructure/bicep-build.png) | Local Bicep build command completed without a visible error. | [Project walkthrough](../project-walkthrough.md) |

The source document also includes temporary-password output and portal screenshots with identifying values. Those originals are intentionally excluded. A successful build, policy creation, or audit event is evidence of that lab step only—not a claim of production readiness or complete security coverage.
