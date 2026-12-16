variable "workload" {
  description = "Nombre corto del sistema"
  type        = string
  default     = "sigec"
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "eastus2"
}

variable "github_repo" {
  description = "Repositorio que despliega (dueño/nombre)"
  type        = string
  default     = "MechatronicCoder/sigec-gestion-cumplimiento"
}
