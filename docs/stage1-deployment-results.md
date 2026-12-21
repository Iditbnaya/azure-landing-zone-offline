# Stage 1 deployment results

On 21 December 2026, a fresh installation of the built-in-only policy baseline
used `Deploy-Stage1.ps1` with `policy_enforcement_phase = "audit"` and the
default management subscription move. These results describe that run, not
the v1.0.0 release or Stage 2.

| Step | Observed result |
|---|---|
| `.\Deploy-Stage1.ps1 -PlanOnly` | Configuration valid; 254 to add, 0 to change, 0 to destroy. |
| `.\Deploy-Stage1.ps1` | Fresh plan matched the approved preview; 254 added, 0 changed, 0 destroyed. |
| Azure hierarchy check | All 11 management groups present. The management subscription moved from Tenant Root to `mg-platform-management`. |
| `.\Deploy-Stage1.ps1 -PlanOnly` after deployment | No changes. |

## What Terraform counted

| Item | Added |
|---|---:|
| Management groups | 11 |
| Custom initiatives containing only Azure built-in policies | 35 |
| Custom policy definitions | 0 |
| Policy assignments | 91 |
| Policy role assignments | 105 |
| Custom role definitions | 5 |
| Management subscription placement | 1 |
| Terraform helpers (`terraform_data` and `time_sleep`) | 6 |
| **Total** | **254** |

The 254 additions include six Terraform helpers, not 254 Azure resources.
The subscription placement moved an existing subscription; it did not create one.

Of the 91 policy assignments, 65 used `DoNotEnforce` and 26 used `Default`.
The latter follow their configured effects and can still enforce in audit mode.

Use these counts as a comparison, not an approval criterion. Review the actual
role grants, scopes, policy effects and subscription placement in your own
[Stage 1 plan](../stage1/README.md), even when the totals match.
