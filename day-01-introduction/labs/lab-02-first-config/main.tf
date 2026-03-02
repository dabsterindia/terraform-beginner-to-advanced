terraform {
  required_version = ">= 1.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Create a simple text file
resource "local_file" "hello" {
  content  = "Hello, Terraform! This file was created by Infrastructure as Code."
  filename = "${path.module}/hello.txt"
}

# Create a file with multiple lines using heredoc syntax
resource "local_file" "notes" {
  content  = <<-EOT
    # Terraform Learning Notes

    Date: Today
    Topic: First Terraform Configuration

    Key Commands:
    - terraform init    : Download providers
    - terraform plan    : Preview changes
    - terraform apply   : Apply changes
    - terraform destroy : Remove resources

    Status: Learning!
  EOT
  filename = "${path.module}/notes.txt"
}

# Output the file paths so we can see them after apply
output "hello_file_path" {
  value       = local_file.hello.filename
  description = "Path to the hello file"
}

output "notes_file_path" {
  value       = local_file.notes.filename
  description = "Path to the notes file"
}
