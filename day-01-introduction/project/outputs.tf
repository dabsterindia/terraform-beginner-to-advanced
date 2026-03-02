output "project_name" {
  description = "Name of the scaffolded project"
  value       = var.project_name
}

output "author" {
  description = "Project author"
  value       = var.author_name
}

output "files_created" {
  description = "List of all files created by this configuration"
  value = sort([
    local_file.readme.filename,
    local_file.gitignore.filename,
    local_file.index_html.filename,
    local_file.app_js.filename,
    local_file.setup_docs.filename,
  ])
}

output "config_files" {
  description = "Environment config files created"
  value       = { for env, file in local_file.env_configs : env => file.filename }
}
