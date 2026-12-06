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

## Running Locally

```powershell
./scripts/Run-Tflint.ps1
```

> **Gotcha:** When running `tflint --recursive --config ...`, TFLint evaluates relative `--config` paths inside *each subdirectory*, which fails on `./.tflint.hcl`. Both `Run-Tflint.ps1` and `run-tflint.sh` resolve an absolute path (`Resolve-Path` / `$(pwd)/.tflint.hcl`) automatically.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`linux_vm`, `network`, `resource_group`, `storage_account`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
