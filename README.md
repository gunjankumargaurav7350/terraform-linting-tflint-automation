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
