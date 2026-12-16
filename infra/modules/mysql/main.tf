terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

resource "random_password" "admin" {
  length  = 24
  special = false
}

# Servidor MySQL con el tamaño que cubre la oferta gratuita de Azure (B1ms y hasta 32 GB).
resource "azurerm_mysql_flexible_server" "this" {
  name                   = var.name
  location               = var.location
  resource_group_name    = var.resource_group_name
  administrator_login    = "sigecadmin"
  administrator_password = random_password.admin.result
  sku_name               = "B_Standard_B1ms"
  version                = "8.4"
  backup_retention_days  = 7
  tags                   = var.tags

  storage {
    size_gb           = 20
    auto_grow_enabled = false
  }

  lifecycle {
    ignore_changes = [zone] # la elige Azure
  }
}

resource "azurerm_mysql_flexible_database" "this" {
  for_each = var.databases

  name                = each.value
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this.name
  charset             = "utf8mb4"
  collation           = "utf8mb4_unicode_ci"
}

# Permite la entrada solo desde servicios de Azure (las Container Apps). El servidor
# exige TLS y contraseña. La red privada está prevista en SGC-37.
resource "azurerm_mysql_flexible_server_firewall_rule" "azure" {
  name                = "servicios-de-azure"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this.name
  start_ip_address    = "0.0.0.0"
  end_ip_address      = "0.0.0.0"
}
