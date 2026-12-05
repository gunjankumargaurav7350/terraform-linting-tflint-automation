# Low-Level Design — Terraform Linting (TFLint)

## Enabled Rules (`.tflint.hcl`)
| Rule / Plugin | Setting | Purpose |
| :--- | :--- | :--- |
| `plugin "terraform"` | `preset = "recommended"` | Core Terraform best practices (version pins, deprecated syntax) |
| `plugin "azurerm"` | `version = "0.27.0"` | Provider-specific Azure region, SKU, and naming checks |
| `terraform_naming_convention` | `format = "snake_case"` | Consistent resource/variable/output naming |
| `terraform_documented_variables` | `enabled = true` | Requires `description` on every input variable |
| `terraform_documented_outputs` | `enabled = true` | Requires `description` on every output |
| `terraform_typed_variables` | `enabled = true` | Requires explicit `type` on every variable |
| `terraform_unused_declarations` | `enabled = true` | Flags dead locals, variables, or data sources |

```mermaid
sequenceDiagram
    autonumber
    participant CI as tflint.yml Workflow
    participant TF as Terraform CLI
    participant TL as TFLint v0.54+
    CI->>TF: fmt -check -recursive && init -backend=false && validate
    CI->>TL: tflint --init --config <abs>/.tflint.hcl
    CI->>TL: tflint --recursive --config <abs>/.tflint.hcl
    TL->>TL: Lint terraform/ and terraform/modules/resource_group/
    TL-->>CI: Exit 0 (0 issues)
```
