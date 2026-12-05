# High-Level Design (HLD) — Terraform Linting Automation with TFLint

## 1. Objective & Scope
Standardize Terraform code quality, naming conventions, typed/documented contracts, and Azure-specific SKU/region correctness using `tflint` and `tflint-ruleset-azurerm`.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Terraform Linting Automation with TFLint HLD &amp; Pipeline Flow" width="100%" />
</p>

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

## 3. Actors & System Components
- **Terraform Author**
- **Pre-Commit Hooks**
- **TFLint CLI + Azurerm Plugin**
- **CI/CD Lint Gate**

## 4. Security, Identity & Trust Boundaries
- Uses `.tflint.hcl` at repository root with `call_module_type = "local"` and `azurerm` ruleset v0.27.0.
- Enforces `snake_case` naming, documented variables/outputs, typed variables, and zero unused declarations.
- Uses absolute config path (`Resolve-Path` / `$(pwd)/.tflint.hcl`) during `--recursive` scans across root and child modules.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> S1["Setup Terraform 1.14.7 & TFLint v0.54.0"]
    S1 --> S2["terraform fmt -check -recursive && validate"]
    S2 --> S3["tflint --init && tflint --recursive --config $(pwd)/.tflint.hcl"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/tflint.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
