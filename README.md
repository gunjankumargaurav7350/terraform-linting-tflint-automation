# Terraform Linting Automation with TFLint

Enforces consistent Terraform conventions across root stacks and child modules using **TFLint** (`recommended` preset + `tflint-ruleset-azurerm`).

## Repository Layout

```text
.
├── .github/workflows/tflint.yml
├── .pre-commit-config.yaml
├── .tflint.hcl
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── scripts/
│   ├── Run-Tflint.ps1
│   └── run-tflint.sh
└── terraform/
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── linux_vm/
    │   ├── network/
    │   ├── resource_group/
    │   └── storage_account/
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    DEV["Terraform + Child Modules"] --> FMT["terraform fmt -check -recursive"]
    FMT --> VAL["terraform validate"]
    VAL --> INIT["tflint --init (azurerm 0.27.0)"]
    INIT --> REC["tflint --recursive --config <abs>/.tflint.hcl"]
    REC --> OK["Zero Lint Errors -> Merge Allowed"]
```

## Step-by-Step Execution Guide

### Prerequisites
- **Terraform** `>= 1.6.0`
- **TFLint** `>= 0.50` (configured via [.tflint.hcl](./.tflint.hcl) with `tflint-ruleset-azurerm`)
- **PowerShell** `7+` / `5.1` (or **Bash** `4+`) and optional **pre-commit**

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/terraform-linting-tflint-automation.git
   cd terraform-linting-tflint-automation
   ```

2. **Format, initialize, and validate Parent + Child modules**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

3. **Initialize TFLint plugins and lint recursively across Parent & Child modules**
   ```powershell
   ./scripts/Run-Tflint.ps1 -Config "./.tflint.hcl"
   ```
   *(Or on Linux/macOS: `bash scripts/run-tflint.sh`)*

4. **(Optional) Enable local git pre-commit hooks**
   ```bash
   pre-commit install
   pre-commit run --all-files
   ```

5. **Apply verified modules to Azure & Teardown**
   ```bash
   az login
   terraform -chdir=terraform plan -out=tfplan
   terraform -chdir=terraform apply tfplan
   # Clean up when done:
   terraform -chdir=terraform destroy
   ```

6. **CI/CD Linting**
   - Automated checks run in [.github/workflows/tflint.yml](./.github/workflows/tflint.yml) and [azure-pipelines.yml](./azure-pipelines.yml).

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`linux_vm`, `network`, `resource_group`, `storage_account`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
