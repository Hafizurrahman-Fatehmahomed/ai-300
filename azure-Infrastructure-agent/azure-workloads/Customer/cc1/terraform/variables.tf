# Variable definitions for exact workload

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = string
}

variable "subnet_address_prefix" {
  description = "Address prefix for the subnet"
  type        = string
}

variable "vm_size" {
  description = "Size of the virtual machine"
  type        = string
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  sensitive   = true
}

variable "admin_password" {
  description = "Admin password for the VM"
  type        = string
  sensitive   = true
}

variable "data_disk_size_gb" {
  description = "Size of the data disk in GB (0 for no data disk)"
  type        = number
  default     = 0
}

variable "environment" {
  description = "Environment name (Development, Test, Acceptance, Production)"
  type        = string
}

variable "cost_center" {
  description = "Cost center tag value"
  type        = string
  default     = "TO_BE_DEFINED"
}

variable "owner" {
  description = "Owner tag value"
  type        = string
  default     = "TO_BE_DEFINED"
}

variable "workload_name" {
  description = "Workload name for tagging"
  type        = string
}

variable "criticality" {
  description = "Criticality level (Low, Medium, High, Critical)"
  type        = string
  default     = "TO_BE_DEFINED"
}
