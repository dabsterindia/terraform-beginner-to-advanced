# Day 1 — Tasks & Practice Exercises

Complete these tasks to reinforce what you learned today. Each task has a difficulty rating and hints if you get stuck.

---

## Task 1: Fix the Broken Config ⭐

The following Terraform code has 3 syntax errors. Find and fix them.

```hcl
terraform {
  required_version = ">= 1.0"
}

resource "local_file" broken_config {
  content = Hello, world!
  filename = /tmp/broken.txt
}

output "file_id" {
  value = local_file.broken_config.id
  description "The file ID"
}
```

**Errors to find:**
1. Missing quotes around resource name
2. Missing quotes around string value
3. Missing `=` in output block

<details>
<summary>💡 Hint</summary>
Resource blocks look like: `resource "type" "name" { ... }` — all three parts need to be present.
String values in HCL always need double quotes: `"value"`.
Assignment in HCL uses `=`: `key = value`.
</details>

---

## Task 2: Create Multiple Files ⭐⭐

Write a Terraform configuration that creates the following files using the `local` provider:

- `config/app.conf` with content: `debug=false\nport=8080`
- `config/db.conf` with content: `host=localhost\nport=5432`
- `config/README.txt` with any content describing these config files

**Requirements:**
- All resources must be in a single `main.tf`
- Add an output for each file's path
- Run `terraform plan` to verify before applying

<details>
<summary>💡 Hint</summary>
You'll need to create three separate `resource "local_file"` blocks.
Use `\n` for newlines inside regular strings, or use heredoc syntax (`<<-EOT ... EOT`) for multi-line content.
The `filename` can include subdirectory paths like `"${path.module}/config/app.conf"`.
</details>

---

## Task 3: Research — Terraform Providers ⭐⭐

Without writing any code, research the following and write your answers:

1. Go to [registry.terraform.io](https://registry.terraform.io) and find the `hashicorp/random` provider. What does it do?

2. What is the difference between `terraform init` and `terraform init -upgrade`?

3. What does the `.terraform.lock.hcl` file contain and why is it important for teams?

4. What is the `path.module` expression we used in the lab? What other `path.*` variables exist?

**Write your answers in a file called `research.md` in this directory.**

---

## Task 4: Use the Random Provider ⭐⭐⭐

Create a Terraform config that:
1. Uses the `hashicorp/random` provider (version `~> 3.5`)
2. Creates a `random_id` resource with `byte_length = 8`
3. Creates a `local_file` resource whose `filename` includes the random ID (so the filename is unique every destroy/apply)
4. Outputs the random ID in hex format

```hcl
# Example usage of random provider:
resource "random_id" "example" {
  byte_length = 8
}
# Access: random_id.example.hex
```

<details>
<summary>💡 Hint</summary>
You'll need two `required_providers` entries: one for `local` and one for `random`.
The filename would look like: `"${path.module}/output-${random_id.example.hex}.txt"`
</details>

---

## Task 5: Explore Terraform State ⭐⭐⭐

After completing Lab 02:

1. Open `terraform.tfstate` in a text editor and answer:
   - What format is it in?
   - What is the `serial` number?
   - What does `lineage` represent?
   - What resource attributes are stored?

2. Run the following commands and explain what each shows:
   ```bash
   terraform state list
   terraform state show local_file.hello
   terraform state show local_file.notes
   ```

3. **Try this experiment:**
   - Run `terraform apply`
   - Manually delete `hello.txt` from the filesystem
   - Run `terraform plan` — what does Terraform say?
   - Run `terraform apply` — what happens?

   **What does this tell you about how Terraform detects drift?**

---

## ✅ Task Completion Checklist

- [ ] Task 1: Fixed broken config and validated it
- [ ] Task 2: Created 3 files with outputs
- [ ] Task 3: Written research answers in `research.md`
- [ ] Task 4: Used random provider to create unique-named files
- [ ] Task 5: Explored state file and answered questions

---

## 📝 Self-Assessment Questions

After completing the tasks, make sure you can answer:

1. What is the purpose of the `terraform {}` block?
2. What is the difference between `terraform plan` and `terraform apply`?
3. Why should you never manually edit `terraform.tfstate`?
4. What makes Terraform "declarative"?
5. What is idempotency and why does Terraform support it?
