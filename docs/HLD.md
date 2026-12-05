# High-Level Design — Terraform Linting (TFLint)

## Objective
`terraform validate` only checks HCL syntax and internal type consistency — it won't catch invalid Azure VM/SKU names, missing variable descriptions, inconsistent `camelCase` naming, or unused local variables. This repository pairs `terraform validate` with TFLint's `recommended` preset and `tflint-ruleset-azurerm` to enforce standards across both root and module directories.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Key Design Decisions
1. **Recursive Enforcement (`tflint --recursive`):** Child modules under `terraform/modules/*` must obey the exact same variable/output documentation and `snake_case` naming rules as root configurations.
2. **Absolute Config Resolution:** Both CI workflows and helper scripts pass `$(pwd)/.tflint.hcl` (Bash) or `(Resolve-Path $Config).Path` (PowerShell) so `--recursive` cleanly applies the root `.tflint.hcl` inside nested module folders.
3. **Shift-Left Pre-Commit:** `.pre-commit-config.yaml` mirrors the CI pipeline locally (`terraform_fmt`, `terraform_validate`, `terraform_tflint`).
