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

variable "github_subject" {
  description = "Cómo se identifica el repositorio ante Azure (sub_claim_prefix de gh api repos/<repo>/actions/oidc/customization/sub)"
  type        = string
  default     = "repo:MechatronicCoder@179059922/sigec-gestion-cumplimiento@1462213709"
}
