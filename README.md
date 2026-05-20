# Terraform Multi-Environment Demo (dev / stage / prod)

A teaching project for Terraform students. Shows the **production-grade pattern**
of separating environments into folders that call shared modules.

---

## What you'll learn

1. How to structure a Terraform project for multiple environments.
2. How **shared modules** are reused with **different inputs** per env.
3. Why this beats Terraform Workspaces for real production work.
4. How **state isolation** keeps dev from accidentally destroying prod.

---

## Project structure

```
.
├── modules/                    ← reusable building blocks (don't edit per env)
│   ├── network/                ← VPC + IGW + Subnet + Route Table
│   ├── ec2/                    ← SG + Key Pair + EC2 (with nginx user_data)
│   └── s3/                     ← S3 bucket + versioning + public-access-block
│
├── environments/               ← one root module PER environment
│   ├── dev/
│   │   ├── main.tf             ← calls ../../modules with dev values
│   │   ├── provider.tf         ← AWS provider for dev region/account
│   │   ├── backend.tf          ← S3 remote state (commented out by default)
│   │   ├── variables.tf        ← variable declarations
│   │   └── terraform.tfvars    ← dev-specific values
│   │
│   ├── stage/                  ← same files, stage-specific values
│   └── prod/                   ← same files, prod-specific values
│
├── .gitignore                  ← keeps state + secrets OUT of git
└── README.md                   ← this file
```

### Why this layout?

- **`modules/` are written ONCE** and reused by all three environments.
  Fix a bug once, every env benefits.
- **Each `environments/<env>/` has its OWN state file**, so `terraform apply`
  in `dev/` cannot touch `prod/` resources. State is the safety boundary.
- **Each env can have its OWN provider config** — different region, different
  AWS account, different role-assumption — without affecting the others.

---

## What gets created

Every environment, when applied, produces:

```
Region (us-east-1)
└── VPC  (10.10.x.x for dev · 10.20.x.x for stage · 10.30.x.x for prod)
    ├── Internet Gateway
    ├── Public Subnet
    │   └── EC2 (Ubuntu 22.04 + nginx hello page)
    ├── Route Table (0.0.0.0/0 → IGW)
    ├── Security Group (SSH 22 + HTTP 80 in, all out)
    └── Key Pair
└── S3 Bucket  (versioning ON in stage+prod, OFF in dev)
```

### Per-environment differences

| | **dev** | **stage** | **prod** |
|---|---|---|---|
| VPC CIDR | `10.10.0.0/16` | `10.20.0.0/16` | `10.30.0.0/16` |
| Instance type | `t2.micro` | `t2.small` | `t3.medium` |
| S3 versioning | OFF | ON | ON |
| S3 `force_destroy` | TRUE (easy teardown) | TRUE | **FALSE** (safety) |
| SSH allowed from | `0.0.0.0/0` | `0.0.0.0/0` | locked-down CIDR |

Reading `environments/<env>/terraform.tfvars` side-by-side is the fastest way
to see what changes between envs.

---

## Setup (one-time)

### 1. Install Terraform
```bash
# Linux / WSL
sudo apt install terraform

# Mac
brew install terraform

# Verify
terraform version    # should be >= 1.5
```

### 2. Configure AWS credentials (NEVER put these in code)

Pick ONE of:

**Option A — environment variables (simplest, recommended for class):**
```bash
export AWS_ACCESS_KEY_ID="AKIA..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_REGION="us-east-1"
```

**Option B — shared credentials file:**
```bash
aws configure         # writes ~/.aws/credentials
```

> ⚠️ **NEVER paste AWS keys into provider.tf or terraform.tfvars.**
> This repo's `.gitignore` blocks common secret filenames, but it cannot
> protect you from a key pasted into a `.tf` file.

### 3. Generate an SSH key (if you don't have one)
```bash
ssh-keygen -t ed25519 -f ~/.ssh/aws-demo -N ""
cat ~/.ssh/aws-demo.pub      # ← copy this string
```

### 4. Fill in the per-env `terraform.tfvars`

For **each** environment you want to deploy, edit
`environments/<env>/terraform.tfvars` and replace:

- `bucket_name` — pick something globally unique like `yourname-myapp-dev`.
- `ssh_public_key` — paste the contents of your `~/.ssh/aws-demo.pub`.
- (Optional) `allowed_ssh_cidrs` for prod — your real office IP.

---

## Deploying

Each environment is **independent**. You `cd` into the folder and run the
normal Terraform commands. The folder boundary is your safety net.

### Deploy dev

```bash
cd environments/dev
terraform init                  # downloads providers + reads ../../modules
terraform plan                  # preview — should say "Plan: N to add"
terraform apply                 # type "yes" to confirm
```

After apply, Terraform prints outputs like:
```
web_url      = "http://X.X.X.X"
ssh_command  = "ssh -i ~/.ssh/aws-demo ubuntu@..."
bucket_name  = "yourname-myapp-dev"
```

Open `web_url` in a browser — you should see **"Hello from dev!"** served
by nginx on the EC2.

### Deploy stage (identical workflow, different folder)
```bash
cd ../stage
terraform init
terraform plan
terraform apply
```

### Deploy prod
```bash
cd ../prod
terraform init
terraform plan
terraform apply
```

Each env's state file lives in its own folder. Dev cannot touch prod.

---

## Tearing down

```bash
cd environments/dev
terraform destroy

cd ../stage
terraform destroy

cd ../prod
terraform destroy        # will REFUSE if S3 bucket has objects (force_destroy=false)
```

Always destroy when you're done with class — leaving an EC2 running costs money.

---

## Promoting to remote state (Phase 2)

The default config uses **local state** (a `terraform.tfstate` file inside
each env folder). This is fine for solo learning, but real teams put state
in S3 so everyone shares it.

To enable S3 backend:

1. **Manually create** (once per env, outside Terraform):
   - An S3 bucket — e.g. `yourname-tfstate-dev`. Enable versioning + encryption.
   - A DynamoDB table — e.g. `terraform-state-lock`. Hash key `LockID` (String).

2. **Uncomment** the `terraform { backend "s3" { ... } }` block in
   `environments/<env>/backend.tf`. Replace the placeholder bucket name.

3. **Migrate** existing local state up:
   ```bash
   cd environments/dev
   terraform init -migrate-state    # answer "yes" when prompted
   ```

Repeat for stage and prod, each with a **different bucket**.

---

## Gotchas to know

| Gotcha | Why it bites you |
|---|---|
| **AMI IDs are region-specific** | `ami-0c7217cdde317cfec` is Ubuntu 22.04 in `us-east-1` only. If you change region, look up the right AMI for that region. |
| **S3 bucket names are GLOBALLY unique** | `myapp-dev` is already taken. Use `yourname-myapp-dev`. |
| **`terraform destroy` deletes EVERYTHING in this folder's state** | There's no "destroy just one resource" by default. Use `-target` carefully. |
| **You must `cd` into the right env folder before any terraform command** | Running `terraform apply` from project root does nothing — there are no .tf files there. |
| **Don't mix state files** | If you accidentally point dev's backend.tf at prod's S3 state key, the next dev apply will destroy prod resources. The bucket+key combo is critical. |
| **`prod` has `force_destroy = false`** | `terraform destroy` will REFUSE to delete a non-empty S3 bucket in prod. This is a feature, not a bug. Empty the bucket first if you really want to nuke it. |

---

## Compared to: Terraform Workspaces

You may have heard of `terraform workspace`. It's a different approach where
ONE config supports multiple state files via `terraform workspace select dev`.

**Why this project doesn't use workspaces:**

| Workspaces | This project (folders) |
|---|---|
| One folder, many state files | One folder per env |
| `terraform.workspace == "prod" ? ...` ternaries everywhere | Each env's main.tf is plain HCL |
| Forgetting to switch workspace = destroying wrong env | `cd` is a physical safety check |
| Hard to use different AWS accounts per env | Trivial — each env has its own `provider.tf` |
| HashiCorp says: not suitable for system decomposition | The pattern HashiCorp recommends |

Workspaces are still useful for **ephemeral PR previews** and quick personal
sandboxes — but for stable dev/stage/prod, folders win.

---

## Lab exercises for students

Try these to deepen understanding. Each builds on the previous.

1. **Apply dev only**, browse the nginx page, then `terraform destroy`.
2. **Compare dev & stage `terraform.tfvars` side-by-side** — what differs?
3. **Add a new variable** `volume_size_gb` to the `ec2` module and a
   `root_block_device { volume_size = var.volume_size_gb }` block.
   Then set it to `8` in dev tfvars and `30` in prod tfvars.
4. **Add a second module call** — create a SECOND S3 bucket in prod (e.g. for
   backups). Notice you can call the same module twice with different inputs.
5. **Break it on purpose**: in dev's `main.tf`, change `source = "../../modules/ec2"`
   to `source = "../../modules/wrong"` and run `terraform init`. Read the
   error. This is what happens when module paths are wrong.

---

## What's NOT in this repo (intentionally)

- AWS access keys / secret keys (use env vars or `~/.aws/credentials`)
- Real S3 bucket names (the tfvars say `REPLACE-ME-...`)
- Real SSH public keys (placeholder included; replace with your own)
- The `.terraform/` working directory or any `*.tfstate` files (gitignored)

If you accidentally commit a secret, **rotate it immediately** — git history
remembers forever, and bots scan public GitHub for keys within minutes.
