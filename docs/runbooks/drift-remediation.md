# Runbook: Terraform State Drift Detection & Remediation

## Purpose
Safely detect, classify, and reconcile cloud infrastructure drift when live AWS or GCP resources diverge from the reviewed Terraform state in Git.

## Trigger Conditions
- Scheduled CI drift-detection job exits with code `2` (changes detected)
- Unexpected `plan` diff appears during an unrelated Pull Request
- Alert fired from CloudTrail / GCP Audit Logs indicating manual console edits in `prod`

## Triage Procedure

### 1. Run a Read-Only Refresh Plan
Never apply immediately when drift is suspected. Generate a refresh-only diff first:
```bash
cd terraform/environments/prod
terraform init -upgrade=false
terraform plan -refresh-only -detailed-exitcode
```

### 2. Classify the Drift
| Drift Type | Examples | Action |
|---|---|---|
| **Benign / Provider-Managed** | Auto-scaled node counts, provider-rotated tags | Update `lifecycle { ignore_changes = [...] }` in the module via PR |
| **Emergency Hotfix (Valid)** | Security group rule or quota bump applied during an incident | Codify the change in Terraform via PR, verify zero diff in `plan`, merge |
| **Unauthorized Manual Change** | Console-opened CIDR `0.0.0.0/0`, ad-hoc IAM policy attachment | Revert via `terraform apply` after confirming no active incident depends on it |

### 3. Reconcile & Verify
1. Open a Pull Request capturing any intentional changes or run an approved `terraform apply` from CI to restore desired state.
2. Confirm clean convergence:
   ```bash
   terraform plan -detailed-exitcode
   # Expected exit code: 0 (No changes)
   ```
3. Record root cause and preventive IAM/SCP guardrail follow-up in the incident tracker.
