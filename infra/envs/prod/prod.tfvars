# Valores del ambiente prod
environment = "prod"
location    = "eastus2"

app_port = 8080

app_min_replicas = 0 # escala a cero por costo; en un sistema real iría en 1
app_max_replicas = 4
app_debug        = false

# Logs más largos en prod. La protección contra purga queda en false para poder
# destruir el ambiente al terminar el curso; en un sistema real iría en true.
log_retention_days         = 60
key_vault_purge_protection = false

tags = {
  Equipo = "SIGEC"
  Curso  = "DevOps Engineer DMC"
}
