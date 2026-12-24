# Troubleshooting Guide

Common errors you may encounter when running Terraform, Ansible, or GitHub Actions — and how to fix them.

---

## 1. `Error: Failed to read backend config file backend.hcl`
- **Cause:** `backend.hcl` is gitignored and hasn't been created in `infrastructure/environments/dev/`.
- **Fix (Local):**
  ```bash
  cd infrastructure/environments/dev
  cp backend.hcl.example backend.hcl
  # Edit with outputs from bootstrap/state-backend
  terraform init -backend-config=backend.hcl
  ```
- **Fix (GitHub Actions):** Verify `TF_STATE_BUCKET` and `TF_LOCK_TABLE` secrets are set in **Settings → Secrets and variables → Actions**.

## 2. `Error acquiring the state lock`
- **Cause:** Another Terraform run is active, or a previous run crashed without releasing the DynamoDB lock.
- **Fix:**
  1. Confirm no GitHub Actions job or teammate is currently running `terraform`.
  2. Release the stale lock using the `ID` printed in the error message:
     ```bash
     terraform -chdir=infrastructure/environments/dev force-unlock <LOCK_ID>
     ```

## 3. `InvalidParameterValue: The requested configuration is currently not supported` (`t2.micro` in `eu-north-1`)
- **Cause:** `eu-north-1` (Stockholm) does not offer `t2.micro`.
- **Fix:** Keep `instance_type = "t3.micro"` (already the default in `variables.tf` and `terraform.tfvars.example`).

## 4. SSH Timeout When Running Ansible
- **Cause:** Your public IP changed or wasn't added to `allowed_ssh_cidrs`.
- **Fix:**
  1. Check your current public IP (`curl -s ifconfig.me`).
  2. Update `allowed_ssh_cidrs = ["<YOUR_IP>/32"]` in `infrastructure/environments/dev/terraform.tfvars`.
  3. Run `make apply` and retry Ansible.

## 5. `Permissions for ~/.ssh/terraform-cloud-foundation are too open`
- **Fix:** Restrict private key file permissions:
  ```bash
  chmod 600 ~/.ssh/terraform-cloud-foundation
  ```

## 6. Docker Container Already Exists / Port 80 Busy
- **Cause:** Manual container started outside Ansible.
- **Fix:** Our `application` role already runs `docker rm -f demo-app` before starting a new container. If another service holds port `80`, inspect with:
  ```bash
  sudo ss -tlnp | grep :80
  ```

## 7. `terraform test` Fails With Missing AWS Credentials
- **Cause:** Running `terraform test` without `mock_provider "aws" {}`.
- **Fix:** Confirm `mock_provider "aws" {}` is at the top of `tests/terraform/networking.tftest.hcl` and run `make test-tf`.
