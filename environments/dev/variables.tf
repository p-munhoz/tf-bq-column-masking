variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = <<EOT
Region for BigQuery dataset and Dataplex taxonomy.
They MUST match. Use the multi-region values for BigQuery multi-region datasets:
  - "eu"   for EU multi-region
  - "us"   for US multi-region
  - "us-central1", "europe-west1", etc. for single regions
EOT
  type        = string
  default     = "eu"
}

variable "email_masked_reader_members" {
  description = <<EOT
Principals who will see masked email data:
  - email column -> SHA256 hash

Examples:
  - "user:analyst@company.com"
  - "group:data-analysts@company.com"
  - "serviceAccount:looker-sa@project.iam.gserviceaccount.com"
EOT
  type        = list(string)
  default     = []
}

variable "salary_masked_reader_members" {
  description = <<EOT
Principals who will see masked salary data:
  - salary column -> NULL

Examples:
  - "user:analyst@company.com"
  - "group:data-analysts@company.com"
  - "serviceAccount:looker-sa@project.iam.gserviceaccount.com"
EOT
  type        = list(string)
  default     = []
}

variable "email_fine_grained_reader_members" {
  description = <<EOT
Principals who will see cleartext email data.
Grant this role sparingly - these users bypass masking on email.

Examples:
  - "user:hr-admin@company.com"
  - "group:hr-team@company.com"
EOT
  type        = list(string)
  default     = []
}

variable "salary_fine_grained_reader_members" {
  description = <<EOT
Principals who will see cleartext salary data.
Grant this role sparingly - these users bypass masking on salary.

Examples:
  - "user:hr-admin@company.com"
  - "group:hr-team@company.com"
EOT
  type        = list(string)
  default     = []
}
