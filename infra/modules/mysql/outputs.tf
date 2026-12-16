output "host" {
  value = azurerm_mysql_flexible_server.this.fqdn
}

output "username" {
  value = azurerm_mysql_flexible_server.this.administrator_login
}

output "password" {
  value     = azurerm_mysql_flexible_server.this.administrator_password
  sensitive = true
}

output "databases" {
  description = "Ambiente => nombre de la base"
  value       = { for k, d in azurerm_mysql_flexible_database.this : k => d.name }
}
