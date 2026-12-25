# CloudSecure Australia — Identity Access Matrix

## 1. Purpose

This document defines the identity and group access structure for the CloudSecure Australia Azure Enterprise Security Lab.

The objective is to implement role-based access management, enforce least privilege, and simplify identity administration through Microsoft Entra ID security groups.

## 2. User and Group Mapping

| Lab identity | Department | Security Group |
|---|---|---|
| Test identity 1 | IT | SG-IT-Admins |
| Test identity 2 | Cloud Engineering | SG-Cloud-Engineers |
| Test identity 3 | HR | SG-HR |
| Test identity 4 | Finance | SG-Finance |
| Test identity 5 | Operations | SG-Operations |

## 3. Security Group Purpose

| Security Group | Intended Responsibility |
|---|---|
| SG-IT-Admins | IT administration activities |
| SG-Cloud-Engineers | Cloud infrastructure management |
| SG-HR | Human Resources systems and information |
| SG-Finance | Finance systems and information |
| SG-Operations | Operational systems and resources |

**Important:** These groups currently organise identities only. They do not automatically grant Microsoft Entra directory roles or Azure resource permissions.

## 4. Least Privilege Principles

The lab follows these principles:

- Users receive access based on their job responsibilities.
- Access is assigned through security groups wherever practical.
- Users should receive only the permissions necessary to perform their duties.
- Privileged administrative access should be separated from standard user accounts.
- Group membership should be reviewed regularly.
- Unnecessary permissions should be removed promptly.

## 5. Current Access Status

| Control | Status |
|---|---|
| Entra ID security groups | Implemented |
| Test user accounts | Implemented |
| Group membership assignments | Implemented |
| Duplicate detection in automation | Tested |
| Azure RBAC assignments | Implemented for Reader on a lab resource group; see the [RBAC report](role-based-access-control.md) |
| Entra directory role assignments | Not yet implemented |
| Conditional Access | Not yet implemented |
| MFA enforcement | Not yet implemented |

## 6. Security Considerations

- SG-IT-Admins is a lab security group, not an actual Entra administrator role.
- Test accounts should not receive unnecessary privileged permissions.
- The primary administrator account must remain separate from ordinary test identities.
- Future privileged access should use carefully scoped permissions and appropriate approval controls.

## 7. Technologies Used

- Microsoft Entra ID
- Microsoft Graph PowerShell SDK
- PowerShell 7
- Role-Based Access Control (RBAC)
- Git and GitHub

## 8. Project Outcome

This stage establishes the foundation for centralised identity administration in CloudSecure Australia.

Automated user provisioning, security group creation, and group membership management demonstrate basic IAM administration and support a least-privilege access model.