variable "app_name" {
  description = "Short identifier for the application. Used in all resource names."
  type        = string
  default     = "STAMPY_APP_NAME"
}

variable "environment" {
  description = "Deployment environment: dev | staging | prod"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "eastus"
}

variable "container_image" {
  description = "Full container image reference (registry/image:tag) deployed to the Container App."
  type        = string
}

variable "container_cpu" {
  description = "vCPU allocated to each Container App replica."
  type        = number
  default     = 0.25
}

variable "container_memory" {
  description = "Memory (GiB) allocated to each Container App replica."
  type        = string
  default     = "0.5Gi"
}

variable "min_replicas" {
  description = "Minimum number of running replicas (0 allows scale-to-zero)."
  type        = number
  default     = 0
}

variable "max_replicas" {
  description = "Maximum number of running replicas."
  type        = number
  default     = 3
}
