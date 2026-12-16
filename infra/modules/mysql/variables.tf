variable "name" {
  description = "Nombre del servidor (único en todo Azure)"
  type        = string
}

variable "location" {
  description = "Región de Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Grupo de recursos donde se crea"
  type        = string
}

variable "databases" {
  description = "Bases de datos: ambiente => nombre"
  type        = map(string)
}

variable "tags" {
  description = "Etiquetas comunes"
  type        = map(string)
  default     = {}
}
