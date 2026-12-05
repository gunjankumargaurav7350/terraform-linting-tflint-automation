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
    ├── main.tf
    ├── modules/resource_group/
    │   ├── main.tf
    │   ├── outputs.tf
    │   ├── variables.tf
    │   └── versions.tf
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

## Running Locally

```powershell
./scripts/Run-Tflint.ps1
```

> **Gotcha:** When running `tflint --recursive --config ...`, TFLint evaluates relative `--config` paths inside *each subdirectory*, which fails on `./.tflint.hcl`. Both `Run-Tflint.ps1` and `run-tflint.sh` resolve an absolute path (`Resolve-Path` / `$(pwd)/.tflint.hcl`) automatically.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
