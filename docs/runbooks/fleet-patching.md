# Runbook: Zero-Downtime Rolling Linux Fleet Patching

## Purpose
Apply security updates across production Linux hosts using `ansible/playbooks/rolling-patch.yml` without causing service interruption.

## Pre-Flight Checklist
- [ ] Verify active Prometheus alerts are clear before starting maintenance
- [ ] Confirm backup / snapshot policy succeeded in the last 24 hours
- [ ] Validate patching in `dev` first and observe for at least 30 minutes
- [ ] Confirm change-control ticket is approved for the `prod` maintenance window

## Execution Steps

### 1. Dry-Run Against Target Inventory
```bash
cd ansible
ansible-playbook -i inventory/dev/hosts.yml playbooks/rolling-patch.yml --check --diff
```

### 2. Run Serialized Production Rollout
The playbook enforces `serial: "25%"` and `max_fail_percentage: 0`, pausing automatically if any host fails package updates or post-patch healthchecks:
```bash
ansible-playbook -i inventory/prod/hosts.yml playbooks/rolling-patch.yml
```

### 3. Post-Patch Verification
- Confirm all hosts return healthy on `node_exporter` (`up{job="node"} == 1` in Prometheus)
- Verify SSH hardening config remains intact (`sshd -t`)
- Confirm rebooted hosts rejoined load balancers / target groups cleanly

## Rollback & Escalation
- If a batch fails health verification, Ansible halts automatically before touching the next batch.
- Keep the affected host cordoned from traffic, inspect `/var/log/apt/history.log` or `journalctl -xe`, and restore from the pre-patch AMI/snapshot if kernel regression occurs.
