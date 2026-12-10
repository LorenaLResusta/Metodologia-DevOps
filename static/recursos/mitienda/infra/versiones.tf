# Infraestructura de MiTienda (UD05) · OpenTofu 1.10 o posterior
terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # Estado en PostgreSQL (máquina ctl). La cadena de conexión llega por PG_CONN_STR
  # y el esquema de cada entorno por -backend-config=entornos/<entorno>.tfbackend
  backend "pg" {}

  # Cifrado del estado y de los planes. La clave llega por TF_VAR_clave_estado.
  encryption {
    key_provider "pbkdf2" "clave" {
      passphrase = var.clave_estado
    }
    method "aes_gcm" "cifrado" {
      keys = key_provider.pbkdf2.clave
    }
    state {
      method   = method.aes_gcm.cifrado
      enforced = true
    }
    plan {
      method   = method.aes_gcm.cifrado
      enforced = true
    }
  }
}

provider "docker" {
  host     = "ssh://${var.usuario_ssh}@${var.servidor}:22"
  ssh_opts = ["-o", "StrictHostKeyChecking=accept-new", "-o", "BatchMode=yes"]
}
