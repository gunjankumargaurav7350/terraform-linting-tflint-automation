# Low-Level Design — Terraform Linting Automation (TFLint)

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`, `var.storage_accounts`, `var.virtual_networks`, `var.virtual_machines` (`map(object(...))`)

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/storage_account` | `azurerm_storage_account`, `azurerm_storage_container` | `id`, `container_ids` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/linux_vm` | `azurerm_network_interface`, `azurerm_linux_virtual_machine` (`Standard_D2s_v5`, Ubuntu 22.04 LTS Gen2) | `vm_id`, `private_ip_address` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant CI as tflint.yml
    participant TF as Terraform CLI
    participant TL as TFLint Recursive
    CI->>TF: fmt -check -recursive && init -backend=false && validate
    CI->>TL: tflint --init && tflint --recursive
    TL-->>CI: Parent + 4 child modules pass azurerm & naming rules
```
