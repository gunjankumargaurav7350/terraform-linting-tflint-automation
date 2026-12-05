# Low-Level Design (LLD) — Terraform Linting Automation with TFLint

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `.tflint.hcl` | Configures `terraform` `recommended` preset, `azurerm` plugin (`0.27.0`), `terraform_naming_convention` (`snake_case`), `terraform_documented_variables`, `terraform_documented_outputs`, `terraform_typed_variables`, and `terraform_unused_declarations`. |
| `terraform/modules/resource_group/` | Compliant child module with pinned `versions.tf`, documented `variables.tf`, and documented `outputs.tf`. |
| `.pre-commit-config.yaml` | Local pre-commit hooks for `terraform_fmt`, `terraform_validate`, and `terraform_tflint`. |
| `scripts/Run-Tflint.ps1` & `scripts/run-tflint.sh` | Resolves absolute `.tflint.hcl` path before running `tflint --init` and `tflint --recursive`. |

## 2. Detailed Execution Sequence (LLD)
```mermaid
sequenceDiagram
    autonumber
    participant CI as GitHub Actions / Local PS1
    participant TF as Terraform CLI
    participant TL as TFLint CLI
    CI->>TF: terraform fmt -check -recursive && init -backend=false && validate
    CI->>TL: tflint --init --config <abs>/.tflint.hcl
    TL-->>CI: azurerm v0.27.0 + recommended preset ready
    CI->>TL: tflint --recursive --config <abs>/.tflint.hcl
    TL->>TL: Inspect terraform/ & terraform/modules/resource_group/
    TL-->>CI: Exit 0 (All rules satisfied)
```

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup TF/TFLint | Fails build immediately on non-zero exit code |
| Stage 2 | bash -n scripts/run-tflint.sh | Fails build immediately on non-zero exit code |
| Stage 3 | TF fmt -recursive & validate | Fails build immediately on non-zero exit code |
| Stage 4 | tflint --init | Fails build immediately on non-zero exit code |
| Stage 5 | tflint --recursive | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/tflint.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
