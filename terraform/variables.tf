variable "location" {
  type        = string
  description = "Primary Azure region for deploying resources."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Deployment environment label (dev, uat, prod)."
  default     = "prod"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the managed Azure Resource Group."
  default     = "rg-tflint-compliant-prod"
}
