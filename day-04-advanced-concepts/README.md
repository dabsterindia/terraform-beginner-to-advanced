# Day 4: Advanced HCL — Dynamic Blocks, Functions & Loops

## 🎯 Learning Objectives

By the end of Day 4, you will:
- Use `count` and `for_each` for resource iteration
- Write `for` expressions to transform data
- Use built-in Terraform functions
- Create `dynamic` blocks for nested configurations
- Use conditional expressions and `null` resources
- Import existing infrastructure into Terraform state
- Use `moved` blocks for refactoring
- Understand `lifecycle` rules

---

## 📖 Theory (90 minutes)

### Count vs. For_each

**`count` — create N copies of a resource:**
```hcl
resource "aws_instance" "web" {
  count         = 3
  instance_type = "t3.micro"
  tags = {
    Name = "web-${count.index}"   # count.index: 0, 1, 2
  }
}

# Reference: aws_instance.web[0], aws_instance.web[1], aws_instance.web[2]
# Problem: if you remove index 1, index 2 becomes index 1 — causes replacement!
```

**`for_each` — create a resource for each item in a map/set:**
```hcl
resource "aws_iam_user" "users" {
  for_each = toset(["alice", "bob", "charlie"])

  name = each.key   # for sets: each.key == each.value

  tags = {
    Name = each.key
  }
}

# Reference: aws_iam_user.users["alice"], aws_iam_user.users["bob"]
# Removing "bob" only destroys bob — no impact on alice or charlie!

# With a map:
resource "aws_s3_bucket" "environments" {
  for_each = {
    dev  = "us-east-1"
    prod = "eu-west-1"
  }

  bucket = "myapp-${each.key}"
  # each.key = "dev" or "prod"
  # each.value = "us-east-1" or "eu-west-1"
}
```

**Use `for_each` over `count` whenever possible!** It gives stable resource addressing.

### For Expressions

Transform lists and maps inline:

```hcl
# List comprehension
variable "names" {
  default = ["alice", "bob", "charlie"]
}

locals {
  # Transform list → list
  upper_names = [for name in var.names : upper(name)]
  # Result: ["ALICE", "BOB", "CHARLIE"]

  # Filter list
  long_names = [for name in var.names : name if length(name) > 4]
  # Result: ["alice", "charlie"]

  # Transform list → map
  name_lengths = { for name in var.names : name => length(name) }
  # Result: { alice = 5, bob = 3, charlie = 7 }

  # Transform map → list
  bucket_names = [for env, region in var.env_regions : "${env}-${region}"]

  # Nested for (flatten)
  all_combinations = [
    for az in ["a", "b"] :
    for tier in ["web", "db"] :
    "${az}-${tier}"
  ]
}
```

### Dynamic Blocks

Generate repeated nested blocks dynamically:

```hcl
variable "ingress_rules" {
  type = list(object({
    port        = number
    protocol    = string
    cidr_blocks = list(string)
    description = string
  }))
  default = [
    { port = 80,  protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], description = "HTTP" },
    { port = 443, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], description = "HTTPS" },
    { port = 22,  protocol = "tcp", cidr_blocks = ["10.0.0.0/8"], description = "SSH" },
  ]
}

resource "aws_security_group" "web" {
  name   = "web-sg"
  vpc_id = aws_vpc.main.id

  # Instead of hardcoding each ingress block...
  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

### Built-in Functions

```hcl
# String functions
upper("hello")              # "HELLO"
lower("HELLO")              # "hello"
trimspace("  hi  ")         # "hi"
replace("hello", "l", "r")  # "herro"
split(",", "a,b,c")         # ["a", "b", "c"]
join("-", ["a", "b", "c"])  # "a-b-c"
format("Hello, %s!", "world") # "Hello, world!"
substr("hello", 0, 3)       # "hel"

# Numeric functions
max(1, 5, 3)     # 5
min(1, 5, 3)     # 1
floor(3.7)       # 3
ceil(3.2)        # 4
abs(-5)          # 5

# Collection functions
length(["a", "b", "c"])          # 3
contains(["a", "b"], "a")        # true
element(["a", "b", "c"], 1)      # "b"
index(["a", "b", "c"], "b")      # 1
flatten([["a", "b"], ["c"]])     # ["a", "b", "c"]
distinct(["a", "b", "a"])        # ["a", "b"]
sort(["c", "a", "b"])            # ["a", "b", "c"]
reverse(["a", "b", "c"])         # ["c", "b", "a"]
concat(["a"], ["b", "c"])        # ["a", "b", "c"]
merge({a=1}, {b=2})              # {a=1, b=2}
keys({a=1, b=2})                 # ["a", "b"]
values({a=1, b=2})               # [1, 2]
lookup({a=1}, "a", 0)            # 1 (0 is default)
toset(["a", "b", "a"])           # {"a", "b"}
tolist(toset(["a", "b"]))        # ["a", "b"]
tomap({"key" = "value"})         # {"key" = "value"}
zipmap(["a","b"], [1,2])         # {"a"=1, "b"=2}

# Encoding
base64encode("hello")            # "aGVsbG8="
base64decode("aGVsbG8=")         # "hello"
jsonencode({key = "value"})      # "{\"key\":\"value\"}"
jsondecode("{\"key\":\"val\"}")  # {key = "val"}
yamlencode({key = "value"})      # "key: value\n"

# File functions
file("./script.sh")              # Read file contents
filebase64("./image.png")        # Read file as base64
templatefile("./template.tpl", { name = "world" })  # Render template

# Type conversion
tostring(42)      # "42"
tonumber("42")    # 42
tobool("true")    # true

# IP/CIDR functions
cidrhost("10.0.0.0/8", 7)        # "10.0.0.7"
cidrsubnet("10.0.0.0/8", 8, 2)   # "10.2.0.0/16"
cidrnetmask("10.0.0.0/8")        # "255.0.0.0"
```

### Conditional Expressions

```hcl
# Ternary operator: condition ? true_value : false_value
locals {
  size     = var.is_prod ? "t3.large" : "t3.micro"
  replicas = var.is_prod ? 3 : 1

  # Conditional resource creation
  db_password = var.use_existing_password ? var.existing_password : random_password.db.result

  # Null to disable optional arguments
  key_pair = var.key_name != "" ? var.key_name : null
}

resource "aws_instance" "web" {
  key_name = local.key_pair  # null means no key pair
}
```

### Lifecycle Rules

```hcl
resource "aws_instance" "web" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  lifecycle {
    # Don't destroy before creating replacement (zero downtime)
    create_before_destroy = true

    # Never destroy this resource (safety for production DBs)
    prevent_destroy = true

    # Ignore changes to specific attributes
    ignore_changes = [
      ami,          # Don't replace instance when new AMI is available
      user_data,    # Don't replace if user_data changes
    ]

    # Custom validation before apply
    precondition {
      condition     = data.aws_ami.ubuntu.architecture == "x86_64"
      error_message = "AMI must be x86_64 architecture."
    }

    # Custom validation after apply
    postcondition {
      condition     = self.public_ip != ""
      error_message = "Instance must have a public IP."
    }
  }
}
```

### Importing Existing Resources

```bash
# Import a manually-created S3 bucket
terraform import aws_s3_bucket.my_bucket my-existing-bucket-name

# Import an EC2 instance
terraform import aws_instance.web i-1234567890abcdef0

# After import, run terraform plan to see if config matches
terraform plan
```

### The `moved` Block (Refactoring)

```hcl
# When you rename a resource, use moved to avoid destroy/create
moved {
  from = aws_instance.old_name
  to   = aws_instance.new_name
}

# When you add for_each to an existing count resource
moved {
  from = aws_instance.web[0]
  to   = aws_instance.web["server-1"]
}
```

---

## 🧪 Labs

### [Lab 01 — Dynamic Blocks & Functions](./labs/lab-01-dynamic-blocks/)
Build dynamic security groups and use Terraform functions.

### [Lab 02 — Loops & Transformations](./labs/lab-02-functions-loops/)
Master `for_each`, `for` expressions, and data transformations.

---

## ✅ Tasks

See [tasks/README.md](./tasks/README.md)

---

## 🏗️ Day 4 Project

See [project/README.md](./project/README.md) — Build an auto-scaling web tier with dynamic configuration.

---

## 🔑 Key Takeaways

- Use `for_each` over `count` for stable resource addressing
- `dynamic` blocks eliminate repeated nested block definitions
- Terraform has 80+ built-in functions — know the most common ones
- `lifecycle.prevent_destroy` is your safety net for production resources
- `moved` blocks enable refactoring without destroying resources
- `terraform import` brings unmanaged resources under Terraform control

---

## ➡️ Next: [Day 5 — Production Patterns & CI/CD](../day-05-production-ready/)
