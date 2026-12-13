variable "subscription_id" {
  type        = string
  description = "(Required) The ID of the Azure Subscription."
}

variable "location" {
  type        = string
  description = "(Required) The location of the Azure resources (e.g. westeurope)."
}

variable "location_abbreviation" {
  type        = string
  description = "(Required) The location abbreviation (e.g. weu)."
}

variable "environment" {
  type        = string
  description = "(Required) The environment name (e.g. test)."
}

variable "workload_name" {
  type        = string
  description = "(Required) The name of the workload."
}

variable "network_subscription_id" {
  type        = string
  description = "(Required) The ID of the network (hub) Azure Subscription."
}

variable "network_workload_name" {
  type        = string
  description = "(Required) The workload name used in the network (hub) Terraform project. The hub resources are looked up with the same environment and location abbreviation as this project."
}

variable "allowed_public_ip_address_ranges" {
  type        = list(string)
  description = "(Optional) The external IP address ranges allowed to access the Azure Key Vault."
  default     = []
}

variable "key_vault_contributor_user_object_ids" {
  type        = list(string)
  description = "(Optional) The Object IDs of the Microsoft Entra ID users assigned the role Key Vault Secrets Officer on the Azure Key Vault."
  default     = []
}

variable "allowed_inbound_address_prefixes" {
  type        = list(string)
  description = "(Optional) The IP address ranges allowed to send inbound traffic to the landing zone subnets. All the other inbound traffic is denied."
  default     = []
}

variable "vnet_address_space" {
  type        = list(string)
  description = "(Optional) The address space of the landing zone Virtual Network."
  default     = ["10.1.0.0/22"]
}

variable "subnet_vm_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Virtual Machine subnet."
  default     = ["10.1.0.0/24"]
}

variable "subnet_keyvault_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Key Vault Private Endpoint subnet."
  default     = ["10.1.1.0/27"]
}

variable "vm_size" {
  type        = string
  description = "(Optional) The size of the Virtual Machine."
  default     = "Standard_B2s"
}

variable "vm_admin_username" {
  type        = string
  description = "(Optional) The administrator username of the Virtual Machine."
  default     = "azureuser"
}

variable "vm_login_user_object_ids" {
  type        = list(string)
  description = "(Optional) The Object IDs of the Microsoft Entra ID users assigned the role Virtual Machine User Login on the Virtual Machine."
  default     = []
}

variable "vm_admin_ssh_public_key" {
  type        = string
  description = "(Required) The SSH public key of the Virtual Machine administrator."
}

variable "log_analytics_retention_in_days" {
  type        = number
  description = "(Optional) The retention of the data in the Log Analytics Workspace, in days (30-730)."
  default     = 30
}

variable "log_analytics_daily_quota_gb" {
  type        = number
  description = "(Optional) The daily ingestion cap of the Log Analytics Workspace, in GB. Use -1 for no cap."
  default     = -1
}

variable "vm_metrics_sampling_frequency_in_seconds" {
  type        = number
  description = "(Optional) The sampling frequency of the Virtual Machine performance counters collected by the Azure Monitor Agent, in seconds."
  default     = 60
}
