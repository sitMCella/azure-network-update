variable "resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group."
}

variable "location" {
  type        = string
  description = "(Required) The location of the Azure resources (e.g. westeurope)."
}

variable "location_abbreviation" {
  type        = string
  description = "(Required) The location abbreviation (e.g. weu)."
}

variable "workload_name" {
  type        = string
  description = "(Required) The name of the workload."
}

variable "environment" {
  type        = string
  description = "(Required) The environment name (e.g. test)."
}

variable "subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the subnet for the Virtual Machine network interface."
}

variable "vm_size" {
  type        = string
  description = "(Required) The size of the Virtual Machine."
}

variable "admin_username" {
  type        = string
  description = "(Required) The administrator username of the Virtual Machine."
}

variable "admin_ssh_public_key" {
  type        = string
  description = "(Required) The SSH public key of the Virtual Machine administrator."
}

variable "login_user_object_ids" {
  type        = list(string)
  description = "(Optional) The Object IDs of the Microsoft Entra ID users assigned the role Virtual Machine User Login on the Virtual Machine."
  default     = []
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "(Required) The Resource ID of the Log Analytics Workspace receiving the Virtual Machine metrics."
}

variable "metrics_sampling_frequency_in_seconds" {
  type        = number
  description = "(Optional) The sampling frequency of the Virtual Machine performance counters, in seconds."
  default     = 60

  validation {
    condition     = var.metrics_sampling_frequency_in_seconds >= 1 && var.metrics_sampling_frequency_in_seconds <= 1800
    error_message = "The metrics_sampling_frequency_in_seconds must be between 1 and 1800."
  }
}

variable "tags" {
  type        = map(string)
  description = "(Optional) The Tags for the Azure resources."
  default     = {}
}
