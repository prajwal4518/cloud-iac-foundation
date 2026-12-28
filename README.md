# Cloud IaC Foundation — Modular Terraform & Ansible (AWS & GCP)

![Architecture Overview](docs/architecture.png)

A production-oriented Infrastructure as Code (IaC) and fleet configuration foundation demonstrating how to replace hand-built AWS and GCP environments with **version-controlled, reviewed, reusable Terraform modules**, **idempotent Ansible roles**, **automated CI/CD guardrails**, and **linked SRE runbooks**.

> **Design Philosophy:** *Infrastructure is a product.* Every cloud resource lives in Git, every change flows through automated linting and policy validation, and every operational task is backed by an actionable runbook.

---

## Key Capabilities

| Layer | Implementation | Problem Solved |
|---|---|---|
| **Multi-Cloud Networking & K8s** | Reusable Terraform modules for **AWS VPC + IAM (IRSA)** and **GCP Private VPC + GKE** | Eliminates manual console provisioning and environment drift |
| **Environment Parity & Cost Control** | Dedicated `dev` and `prod` compositions with cost-aware defaults (single NAT in `dev`, multi-AZ HA in `prod`) | Prevents dev environments from burning production cloud budgets |
| **Idempotent Fleet Config** | Reusable **Ansible roles** for CIS-aligned Linux hardening and Prometheus `node_exporter` | Standardizes OS security and observability across Linux fleets |
| **Zero-Downtime Operations** | Serialized `rolling-patch.yml` playbook with pre/post healthchecks | Patches production fleets safely without full-service outages |
| **Shift-Left CI Guardrails** | GitHub Actions running `terraform fmt`, `terraform validate`, `tflint`, **Checkov**, `ansible-lint`, and policy tests | Catches misconfigurations and security issues before merge |
| **Runbook-Driven Ops** | Actionable runbooks for [drift remediation](docs/runbooks/drift-remediation.md) and [fleet patching](docs/runbooks/fleet-patching.md) | Reduces incident MTTR and eliminates tribal knowledge |

---

## Repository Layout

```text
cloud-iac-foundation/
├── .github/workflows/iac-ci.yml         # Automated fmt, validate, Checkov, ansible-lint & guardrail tests
├── Makefile                             # Standard developer & CI commands
├── docs/
│   ├── architecture.png                 # High-level multi-cloud IaC architecture diagram
│   └── runbooks/
│       ├── drift-remediation.md         # Safe Terraform state drift investigation & recovery
│       └── fleet-patching.md            # Rolling OS patching procedure & rollback guide
├── terraform/
│   ├── modules/
│   │   ├── aws-vpc-baseline/            # Multi-AZ VPC, public/private subnets, VPC Flow Logs, NAT cost toggle
│   │   ├── aws-iam-workload-role/       # Least-privilege OIDC/IRSA IAM role with permission boundary support
│   │   └── gcp-vpc-gke-baseline/        # Private GCP VPC, secondary Pod/Svc CIDRs, Cloud NAT & Private GKE
│   └── environments/
│       ├── dev/                         # Cost-optimized dev composition + remote backend template
│       └── prod/                        # HA multi-AZ prod composition + remote backend template
├── ansible/
│   ├── ansible.cfg                      # Production-safe SSH pipelining & role resolution
│   ├── inventory/{dev,prod}/hosts.yml   # Environment-scoped inventories
│   ├── playbooks/
│   │   ├── site.yml                     # Full host baseline hardening + Prometheus node_exporter
│   │   └── rolling-patch.yml            # Serialized rolling security updates with health verification
│   └── roles/
│       ├── linux_hardening/             # SSH hardening, sysctl kernel tuning, UFW & fail2ban
│       └── node_exporter/               # Least-privilege Prometheus node_exporter systemd service
└── tests/
    └── test_iac_guardrails.py           # Automated policy & structure test suite
```

---

## Quick Start

### 1. Run Local Formatting & Guardrail Tests
```bash
make fmt-check
make test
```

### 2. Provision a Dev Environment (Terraform)
```bash
cd terraform/environments/dev
cp backend.tf.example backend.tf
cp terraform.tfvars.example terraform.tfvars
# Update bucket/state coordinates and account/project IDs in backend.tf & terraform.tfvars

terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### 3. Harden & Monitor Linux Fleets (Ansible)
```bash
cd ansible
# Dry-run first (check mode + diff)
ansible-playbook -i inventory/dev/hosts.yml playbooks/site.yml --check --diff

# Apply baseline hardening & node_exporter
ansible-playbook -i inventory/dev/hosts.yml playbooks/site.yml

# Execute zero-downtime rolling OS patches
ansible-playbook -i inventory/prod/hosts.yml playbooks/rolling-patch.yml
```

---

## Security & Reliability Highlights

- **Zero Hardcoded Secrets**: All remote backends, credentials, and environment variables use templates (`*.example`) and OIDC/Workload Identity federation rather than static long-lived keys.
- **Least-Privilege IAM**: The `aws-iam-workload-role` module scopes trust policies to specific EKS OIDC namespaces/service accounts and supports mandatory IAM permission boundaries.
- **Auditability by Default**: AWS VPC Flow Logs and GCP VPC flow logging are enabled with configurable retention windows (`dev` vs `prod`), and all resources enforce standardized `Environment`, `ManagedBy`, and `Owner` tags/labels.
- **Safe Rolling Changes**: Ansible's `rolling-patch.yml` updates hosts in batches (`serial: "25%"`) with `max_fail_percentage: 0` so any failure halts rollout immediately.

---

## Author

**Prajwal Padal** — DevOps & Cloud Engineer (AWS, GCP, Terraform, Kubernetes, Ansible, CI/CD)
- **Upwork**: [Prajwal Padal — DevOps & Cloud Engineer](https://www.upwork.com/freelancers/~01f32cf0d403c851c5)
- **LinkedIn**: [linkedin.com/in/prajwalpadal](https://www.linkedin.com/in/prajwalpadal/)
