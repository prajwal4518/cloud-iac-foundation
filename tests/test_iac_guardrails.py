import pathlib
import re
import unittest
import yaml

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent


class TestIaCGuardrails(unittest.TestCase):
    """Static policy and structural guardrails for Terraform & Ansible IaC."""

    def test_all_yaml_files_parse_cleanly(self):
        yaml_files = list(REPO_ROOT.rglob("*.yml")) + list(REPO_ROOT.rglob("*.yaml"))
        self.assertGreater(len(yaml_files), 5, "Expected Ansible & CI YAML files")
        for path in yaml_files:
            with path.open("r", encoding="utf-8") as fh:
                parsed = yaml.safe_load(fh)
            self.assertIsNotNone(parsed, f"YAML file parsed as empty: {path}")

    def test_no_hardcoded_secrets_or_private_keys(self):
        secret_patterns = [
            re.compile(r"AKIA[0-9A-Z]{16}"),
            re.compile(r"-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----"),
            re.compile(r"AIza[0-9A-Za-z\-_]{35}"),
        ]
        for path in REPO_ROOT.rglob("*"):
            if not path.is_file() or path.suffix in {".png", ".jpg", ".pyc"} or ".git" in path.parts:
                continue
            content = path.read_text(encoding="utf-8", errors="ignore")
            for pattern in secret_patterns:
                self.assertIsNone(
                    pattern.search(content),
                    f"Potential secret detected in {path.relative_to(REPO_ROOT)}",
                )

    def test_terraform_modules_define_standard_interface_files(self):
        modules_dir = REPO_ROOT / "terraform" / "modules"
        modules = [p for p in modules_dir.iterdir() if p.is_dir()]
        self.assertEqual(len(modules), 3, "Expected 3 reusable cloud Terraform modules")
        for mod in modules:
            for required in ("main.tf", "variables.tf", "outputs.tf", "versions.tf"):
                self.assertTrue(
                    (mod / required).is_file(),
                    f"Module {mod.name} missing required file {required}",
                )

    def test_prod_environment_enforces_ha_and_deletion_protection(self):
        prod_main = (REPO_ROOT / "terraform" / "environments" / "prod" / "main.tf").read_text(
            encoding="utf-8"
        )
        self.assertIn("single_nat_gateway      = false", prod_main)
        self.assertIn("deletion_protection     = true", prod_main)

    def test_dev_environment_uses_cost_optimized_single_nat(self):
        dev_main = (REPO_ROOT / "terraform" / "environments" / "dev" / "main.tf").read_text(
            encoding="utf-8"
        )
        self.assertIn("single_nat_gateway      = true", dev_main)

    def test_ansible_hardening_disables_root_and_password_ssh(self):
        defaults = yaml.safe_load(
            (REPO_ROOT / "ansible" / "roles" / "linux_hardening" / "defaults" / "main.yml").read_text(
                encoding="utf-8"
            )
        )
        self.assertEqual(defaults["linux_hardening_permit_root_login"], "no")
        self.assertEqual(defaults["linux_hardening_password_authentication"], "no")

    def test_rolling_patch_enforces_serial_batching_and_zero_fail_tolerance(self):
        playbook = yaml.safe_load(
            (REPO_ROOT / "ansible" / "playbooks" / "rolling-patch.yml").read_text(encoding="utf-8")
        )
        self.assertIsInstance(playbook, list)
        self.assertEqual(playbook[0]["serial"], "25%")
        self.assertEqual(playbook[0]["max_fail_percentage"], 0)

    def test_runbooks_and_architecture_diagram_exist(self):
        self.assertTrue((REPO_ROOT / "docs" / "architecture.png").is_file())
        self.assertTrue((REPO_ROOT / "docs" / "runbooks" / "drift-remediation.md").is_file())
        self.assertTrue((REPO_ROOT / "docs" / "runbooks" / "fleet-patching.md").is_file())


if __name__ == "__main__":
    unittest.main()
