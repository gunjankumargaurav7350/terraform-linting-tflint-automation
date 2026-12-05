# Terraform Linting Automation with TFLint

Enterprise **Terraform Linting Gate** powered by **TFLint** (`terraform` recommended preset + `tflint-ruleset-azurerm`), enforcing naming conventions, typed/documented variables & outputs, pinned versions, and zero unused declarations.

## Configured Rules (`.tflint.hcl`)
- `preset = "recommended"` for Terraform best practices
- `azurerm` plugin (`tflint-ruleset-azurerm`) for Azure SKU, region, and resource-specific validation
- Enforced variable/output descriptions & types, naming conventions (`snake_case`), and `required_version` / `required_providers`

## Local Usage
```bash
tflint --init
tflint --recursive
```

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Terraform Linting Automation with TFLint Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Standardize Terraform code quality, naming conventions, typed/documented contracts, and Azure-specific SKU/region correctness using `tflint` and `tflint-ruleset-azurerm`.

```mermaid
flowchart LR
    MOD["Root Terraform + Child Modules"] --> FMT["terraform fmt -check -recursive"]
    FMT --> VAL["terraform validate"]
    VAL --> INIT["tflint --init (Load azurerm 0.27.0 plugin)"]
    INIT --> LINT["tflint --recursive (Enforce snake_case, docs, types)"]
    LINT --> GATE{"0 Warnings/Errors?"}
    GATE -- "Yes" --> OK["Lint Gate Passed"]
    GATE -- "No" --> FIX["Return Annotated Lint Errors"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> S1["Setup Terraform 1.14.7 & TFLint v0.54.0"]
    S1 --> S2["terraform fmt -check -recursive && validate"]
    S2 --> S3["tflint --init && tflint --recursive --config $(pwd)/.tflint.hcl"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `.tflint.hcl` | Configures `terraform` `recommended` preset, `azurerm` plugin (`0.27.0`), `terraform_naming_convention` (`snake_case`), `terraform_documented_variables`, `terraform_documented_outputs`, `terraform_typed_variables`, and `terraform_unused_declarations`. |
| `terraform/modules/resource_group/` | Compliant child module with pinned `versions.tf`, documented `variables.tf`, and documented `outputs.tf`. |
| `.pre-commit-config.yaml` | Local pre-commit hooks for `terraform_fmt`, `terraform_validate`, and `terraform_tflint`. |
| `scripts/Run-Tflint.ps1` & `scripts/run-tflint.sh` | Resolves absolute `.tflint.hcl` path before running `tflint --init` and `tflint --recursive`. |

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
