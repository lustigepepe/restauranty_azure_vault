variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "hagen-restauranty-rg2"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralus"
}

variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = "hagen-vault-aks"
}

variable "key_vault_name" {
  description = "Azure Key Vault name (must be globally unique, 3-24 chars)"
  type        = string
  default     = "hagen-vault-kv"
}

variable "environment" {
  description = "Deployment environment tag"
  type        = string
  default     = "production"
}

# ── Sensitive: set via GitHub Actions secrets, never in tfvars in git ──────────

variable "jwt_secret" {
  description = "JWT signing secret"
  type        = string
  sensitive   = true
}

variable "mongodb_uri" {
  description = "MongoDB connection string"
  type        = string
  sensitive   = true
}

variable "cloud_name" {
  description = "Cloudinary cloud name"
  type        = string
  sensitive   = true
}

variable "cloud_api_key" {
  description = "Cloudinary API key"
  type        = string
  sensitive   = true
}

variable "cloud_api_secret" {
  description = "Cloudinary API secret"
  type        = string
  sensitive   = true
}
