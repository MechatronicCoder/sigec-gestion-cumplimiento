# Valores del ambiente dev (no contiene secretos: la suscripción va en ARM_SUBSCRIPTION_ID)
environment = "dev"
location    = "eastus2"

app_port = 8080

app_min_replicas = 0 # escala a cero cuando no hay tráfico (ahorra costos)
app_max_replicas = 2
app_debug        = false # la URL es pública: las páginas de error no deben mostrar detalles

tags = {
  Equipo = "SIGEC"
  Curso  = "DevOps Engineer DMC"
}
