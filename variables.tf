variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "rg-aks-zerotrust-prod"
}

variable "location" {
  description = "Azure datacenter location for deployment"
  type        = string
  default     = "eastus2"
}

variable "cluster_name" {
  description = "Name of the Azure Kubernetes Service cluster"
  type        = string
  default     = "aks-zerotrust-production"
}

variable "vnet_cidr" {
  description = "CIDR block for the Virtual Network"
  type        = string
  default     = "10.240.0.0/16"
}

variable "aks_subnet_cidr" {
  description = "Subnet CIDR reserved for AKS nodes"
  type        = string
  default     = "10.240.0.0/20"
}

variable "private_endpoints_subnet_cidr" {
  description = "Subnet CIDR reserved for Azure Private Endpoints (Key Vault, ACR)"
  type        = string
  default     = "10.240.16.0/24"
}

variable "kubernetes_version" {
  description = "Target Kubernetes control plane and node pool version"
  type        = string
  default     = "1.29.2"
}

variable "system_node_count" {
  description = "Default number of nodes in the system node pool"
  type        = number
  default     = 3
}

variable "user_node_min_count" {
  description = "Minimum autoscaling nodes in user workload pool"
  type        = number
  default     = 3
}

variable "user_node_max_count" {
  description = "Maximum autoscaling nodes in user workload pool"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Global tags applied to all Azure resources"
  type        = map(string)
  default = {
    Environment = "production"
    Owner       = "Tayyab Masood"
    Project     = "terraform-azure-aks-zero-trust"
    Compliance  = "NIST-800-207-ZeroTrust"
  }
}
