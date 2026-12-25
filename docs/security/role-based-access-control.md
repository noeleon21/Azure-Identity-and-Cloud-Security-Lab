## Azure RBAC Implementation

### Implemented Role Assignment

| Security Group | Azure Role | Scope | Status |
|---|---|---|---|
| SG-Cloud-Engineers | Reader | rg-iam-lab-australiaeast | Implemented |

The Reader role allows members of SG-Cloud-Engineers to view supported Azure resources within the assigned resource group without granting resource modification permissions.

### Built-in Role Permission Analysis

Azure CLI was used to inspect the built-in Reader, Contributor and Owner role definitions.

| Role | Actions | Access |
|---|---|---|
| Reader | `*/read` | Read-only resource access |
| Contributor | `*` with exclusions | Resource management without role assignment administration |
| Owner | `*` | Full resource management and access delegation |

### Security Design Decisions

- Apply least privilege when assigning Azure permissions.
- Prefer security groups over assigning permissions individually.
- Use Reader for users who only need visibility.
- Use Contributor only when resource modification is required.
- Restrict Owner to authorised administrators.
- Review role assignments regularly to identify unnecessary privileges.

### Validation Evidence

- Confirmed the Reader role assignment for SG-Cloud-Engineers.
- Inspected the built-in Reader role definition using Azure CLI.
- Inspected the built-in Contributor role definition using Azure CLI.
- Inspected the built-in Owner role definition using Azure CLI.

### Outcome

Implemented and examined Azure RBAC using security-group-based access control. Demonstrated understanding of role permissions, scope and least-privilege principles.