output "mysql" {
  description = "Conexión a MySQL que leen los ambientes"
  sensitive   = true
  value = {
    host      = module.mysql.host
    username  = module.mysql.username
    password  = module.mysql.password
    databases = module.mysql.databases
  }
}

output "github_client_id" {
  description = "Valor de AZURE_CLIENT_ID en GitHub"
  value       = module.github.client_id
}
