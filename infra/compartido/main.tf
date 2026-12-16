# RECURSOS COMPARTIDOS POR LOS TRES AMBIENTES
# - Servidor MySQL, con una base por ambiente (un solo servidor por costo).
# - Identidad con la que GitHub Actions entra a Azure, sin contraseñas (OIDC).
# Se aplica a mano, después de bootstrap y antes que los ambientes.

terraform {
  required_version = ">= 1.8.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.50" # acepta MySQL 8.4
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  backend "azurerm" {}
}

provider "azurerm" {
  resource_provider_registrations = "none"
  resource_providers_to_register  = ["Microsoft.DBforMySQL", "Microsoft.ManagedIdentity"]
  features {}
}

locals {
  ambientes = toset(["dev", "test", "prod"])
  base      = "${var.workload}-shared-${var.location}-001"

  tags = {
    Proyecto  = "SIGEC"
    Ambiente  = "compartido"
    ManagedBy = "Terraform"
  }
}

data "azurerm_subscription" "actual" {}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.base}"
  location = var.location
  tags     = local.tags
}

module "mysql" {
  source = "../modules/mysql"

  name                = "mysql-${local.base}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  databases           = { for a in local.ambientes : a => "${var.workload}_${a}" }
  tags                = local.tags
}

module "github" {
  source = "../modules/identity"

  name                = "id-${var.workload}-github-${var.location}-001"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags
}

# GitHub solo obtiene acceso desde un environment del repositorio (dev, test o prod).
resource "azurerm_federated_identity_credential" "github" {
  for_each = local.ambientes

  name                = "github-${each.key}"
  resource_group_name = azurerm_resource_group.this.name
  parent_id           = module.github.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_repo}:environment:${each.key}"
}

resource "azurerm_role_assignment" "github" {
  for_each = toset(["Contributor", "Key Vault Administrator"])

  scope                = data.azurerm_subscription.actual.id
  role_definition_name = each.key
  principal_id         = module.github.principal_id
  principal_type       = "ServicePrincipal"
}

# Puede asignar roles, pero solo los dos de Key Vault que usan los ambientes.
data "azurerm_role_definition" "key_vault" {
  for_each = toset(["Key Vault Administrator", "Key Vault Secrets User"])
  name     = each.key
  scope    = data.azurerm_subscription.actual.id
}

locals {
  roles_permitidos = join(", ", [for r in data.azurerm_role_definition.key_vault : basename(r.id)])
}

resource "azurerm_role_assignment" "github_roles" {
  scope                = data.azurerm_subscription.actual.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = module.github.principal_id
  principal_type       = "ServicePrincipal"
  condition_version    = "2.0"
  condition            = <<-EOT
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
      OR
      (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.roles_permitidos}})
    )
    AND
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'}))
      OR
      (@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.roles_permitidos}})
    )
  EOT
}
