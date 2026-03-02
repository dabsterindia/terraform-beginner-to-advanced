variable "project_name" {
  description = "Name of the project to scaffold"
  type        = string
  default     = "my-webapp"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "author_name" {
  description = "Name of the project author"
  type        = string
  default     = "Student"
}

variable "description" {
  description = "Brief description of the project"
  type        = string
  default     = "A web application built with Terraform scaffolding"
}

variable "environments" {
  description = "List of environment config files to create"
  type        = list(string)
  default     = ["dev", "prod"]
}
