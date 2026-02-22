# BigQuery Column-Level Security — Terraform

Companion repository for the blog post:
**"Secure Your PII: A Complete Guide to Column-Level Security & Data Masking in BigQuery"**

This project provisions the full BigQuery column-level security stack:

- Dataplex taxonomy + policy tags
- Data masking policies (SHA256 for email, NULL block for salary)
- IAM bindings (Masked Reader + Fine-Grained Reader)
- BigQuery dataset + `users` table with policy tags applied to columns

---

## Project Structure

```
.
├── README.md
├── modules/
│   └── column_security/        # Reusable module: taxonomy + tags + policies
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    └── dev/                    # Example environment wiring it all together
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── terraform.tfvars.example
```

---

## Prerequisites

- Terraform >= 1.5
- A GCP project with billing enabled
- The following APIs enabled:
  - `bigquery.googleapis.com`
  - `datacatalog.googleapis.com`
  - `bigquerydatapolicy.googleapis.com`
- A service account (or your user account) with:
  - `roles/bigquery.admin`
  - `roles/datacatalog.admin`
  - `roles/bigquerydatapolicy.admin`

---

## Quick Start

```bash
cd environments/dev

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project ID, region, and users

terraform init
terraform plan
terraform apply
```

## ⚠️ Deployment Order Note

Due to GCP API propagation delays, you may occasionally need to apply in two passes:

```bash
# Pass 1: taxonomy + tags + policies
terraform apply -target=module.column_security

# Pass 2: everything else (table schema with policy tags)
terraform apply
```

---

## Testing Access

After applying, test with the BigQuery console or `bq` CLI:

```bash
# As a masked reader (sees SHA256 hash for email, error for salary)
bq query --nouse_cache --use_legacy_sql=false \
  'SELECT * FROM `YOUR_PROJECT.raw_tf.users`'

# Verify policy tags are applied
bq show --schema --format=prettyjson YOUR_PROJECT:raw_tf.users
```
