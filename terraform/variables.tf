variable "aws_region" {
  description = "region de aws donde se despliega todo"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "prefijo para nombres y etiquetas"
  type        = string
  default     = "tfc"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name solo admite minusculas, numeros y guiones."
  }
}

variable "vpc_cidr" {
  description = "rango de la vpc"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr no es un cidr valido."
  }
}

variable "public_subnet_cidr" {
  description = "rango de la subred publica, dentro de la vpc"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrhost(var.public_subnet_cidr, 0))
    error_message = "public_subnet_cidr no es un cidr valido."
  }
}

variable "admin_cidr" {
  description = "mi ip publica en /32, la unica que entra al dashboard y a la web"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && endswith(var.admin_cidr, "/32")
    error_message = "admin_cidr tiene que ser una ip en /32."
  }
}
