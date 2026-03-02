terraform {
  required_version = ">= 1.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

locals {
  project_root = "${path.module}/${var.project_name}"
}

# Project README
resource "local_file" "readme" {
  filename = "${local.project_root}/README.md"
  content  = <<-EOT
    # ${var.project_name}

    ${var.description}

    ## Author
    ${var.author_name}

    ## Project Structure
    ```
    ${var.project_name}/
    ├── README.md
    ├── .gitignore
    ├── src/
    │   ├── index.html
    │   └── app.js
    ├── config/
    │   ├── dev.conf
    │   └── prod.conf
    └── docs/
        └── setup.md
    ```

    ## Getting Started

    See `docs/setup.md` for setup instructions.

    ---
    *This project was scaffolded using Terraform on ${timestamp()}*
  EOT
}

# .gitignore
resource "local_file" "gitignore" {
  filename = "${local.project_root}/.gitignore"
  content  = <<-EOT
    # Dependencies
    node_modules/
    vendor/

    # Build output
    dist/
    build/
    .next/

    # Environment files
    .env
    .env.local
    .env.*.local

    # IDE files
    .idea/
    .vscode/
    *.swp

    # OS files
    .DS_Store
    Thumbs.db

    # Logs
    *.log
    npm-debug.log*
  EOT
}

# HTML template
resource "local_file" "index_html" {
  filename = "${local.project_root}/src/index.html"
  content  = <<-EOT
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>${var.project_name}</title>
    </head>
    <body>
        <h1>Welcome to ${var.project_name}</h1>
        <p>${var.description}</p>
        <script src="app.js"></script>
    </body>
    </html>
  EOT
}

# JavaScript template
resource "local_file" "app_js" {
  filename = "${local.project_root}/src/app.js"
  content  = <<-EOT
    // ${var.project_name} - Main Application
    // Author: ${var.author_name}

    'use strict';

    console.log('${var.project_name} initialized');

    // TODO: Add your application logic here
  EOT
}

# Environment config files using for_each
resource "local_file" "env_configs" {
  for_each = toset(var.environments)

  filename = "${local.project_root}/config/${each.key}.conf"
  content  = <<-EOT
    # ${upper(each.key)} Environment Configuration
    # Project: ${var.project_name}
    # Author: ${var.author_name}

    APP_NAME=${var.project_name}
    ENVIRONMENT=${each.key}
    DEBUG=${each.key == "dev" ? "true" : "false"}
    LOG_LEVEL=${each.key == "dev" ? "debug" : "info"}
    PORT=8080
  EOT
}

# Setup documentation
resource "local_file" "setup_docs" {
  filename = "${local.project_root}/docs/setup.md"
  content  = <<-EOT
    # Setup Instructions

    ## Prerequisites

    - Node.js >= 16
    - npm or yarn

    ## Installation

    ```bash
    # Clone the repository
    git clone <repo-url>
    cd ${var.project_name}

    # Install dependencies
    npm install

    # Start development server
    npm run dev
    ```

    ## Configuration

    Copy the appropriate config file for your environment:

    ```bash
    cp config/dev.conf .env     # For development
    cp config/prod.conf .env    # For production
    ```

    ## Available Environments

    ${join("\n", [for env in var.environments : "- **${env}**: config/${env}.conf"])}
  EOT
}
