terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

data "azurerm_client_config" "current" {}

# ── Resource Group ─────────────────────────────────────────────────────────────
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

# ── AKS Cluster ────────────────────────────────────────────────────────────────
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = var.cluster_name

  default_node_pool {
    name                = "default"
    node_count          = 2
    vm_size             = "Standard_B2s"
    os_disk_size_gb     = 30
    enable_auto_scaling = true
    min_count           = 2
    max_count           = 4
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "kubenet"
    load_balancer_sku = "standard"
  }

  # ✅ Enable the Secrets Store CSI Driver + Azure Key Vault Provider
  key_vault_secrets_provider {
    secret_rotation_enabled  = true
    secret_rotation_interval = "2m"
  }

  # ✅ Enable Workload Identity (needed for ESO approach)
  workload_identity_enabled = true
  oidc_issuer_enabled       = true

  tags = local.common_tags
}

# ── Azure Key Vault ────────────────────────────────────────────────────────────
resource "azurerm_key_vault" "kv" {
  name                       = var.key_vault_name
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false # set true for production

  # Allow the pipeline/deployer (current SP) to manage secrets
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    secret_permissions = ["Get", "List", "Set", "Delete", "Purge", "Recover"]
  }

  # Allow AKS kubelet identity to read secrets (used by CSI Driver)
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id

    secret_permissions = ["Get", "List"]
  }

  tags = local.common_tags
}

# ── Secrets (initial values supplied via tfvars / GitHub Actions secrets) ──────
resource "azurerm_key_vault_secret" "jwt_secret" {
  name         = "SECRET"
  value        = var.jwt_secret
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "mongodb_uri" {
  name         = "MONGODB-URI"
  value        = var.mongodb_uri
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "cloud_name" {
  name         = "CLOUD-NAME"
  value        = var.cloud_name
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "cloud_api_key" {
  name         = "CLOUD-API-KEY"
  value        = var.cloud_api_key
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "cloud_api_secret" {
  name         = "CLOUD-API-SECRET"
  value        = var.cloud_api_secret
  key_vault_id = azurerm_key_vault.kv.id
}

locals {
  common_tags = {
    project     = "restauranty"
    environment = var.environment
    managed_by  = "terraform"
  }
}
