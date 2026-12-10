variable "entorno" {
  description = "Nombre del entorno"
  type        = string
  validation {
    condition     = contains(["revision", "produccion"], var.entorno)
    error_message = "El entorno debe ser revision o produccion."
  }
}

variable "servidor" {
  description = "Nombre o IP del servidor Docker del entorno"
  type        = string
}

variable "usuario_ssh" {
  description = "Usuario con acceso a Docker en el servidor"
  type        = string
  default     = "devops"
}

variable "puerto_web" {
  description = "Puerto publicado del servicio web"
  type        = number
  default     = 8080
}

variable "version_app" {
  description = "Etiqueta de las imágenes de MiTienda (hash corto del commit)"
  type        = string
}

variable "registro" {
  description = "Prefijo de las imágenes en el registro"
  type        = string
}

variable "replicas_api" {
  description = "Número de contenedores de la API"
  type        = number
  default     = 1
  validation {
    condition     = var.replicas_api >= 1 && var.replicas_api <= 4
    error_message = "Entre 1 y 4 réplicas."
  }
}

variable "memoria_api_mb" {
  description = "Límite de memoria de cada contenedor de la API (MB)"
  type        = number
  default     = 256
}

variable "clave_estado" {
  description = "Frase de paso para cifrar el estado (TF_VAR_clave_estado)"
  type        = string
  sensitive   = true
}
