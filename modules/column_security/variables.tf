variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Region for the taxonomy and data policies. Must match the BigQuery dataset location (e.g. 'eu', 'us', 'us-central1')."
  type        = string
}

variable "taxonomy_display_name" {
  description = "Display name for the Dataplex taxonomy"
  type        = string
  default     = "Data Governance"
}

variable "email_masked_reader_members" {
  description = <<EOT
List of principals who can see masked email data (SHA256 hash for email).
Format: ["user:analyst@company.com", "serviceAccount:sa@project.iam.gserviceaccount.com", "group:analysts@company.com"]
EOT
  type        = list(string)
  default     = []
}

variable "salary_masked_reader_members" {
  description = <<EOT
List of principals who can see masked salary data (NULL for salary).
Format: ["user:analyst@company.com", "serviceAccount:sa@project.iam.gserviceaccount.com", "group:analysts@company.com"]
EOT
  type        = list(string)
  default     = []
}

variable "email_fine_grained_reader_members" {
  description = <<EOT
List of principals who can see cleartext email data.
Format: ["user:hr-admin@company.com", "group:hr-team@company.com"]
Grant this sparingly — these users bypass masking.
EOT
  type        = list(string)
  default     = []
}

variable "salary_fine_grained_reader_members" {
  description = <<EOT
List of principals who can see cleartext salary data.
Format: ["user:hr-admin@company.com", "group:hr-team@company.com"]
Grant this sparingly — these users bypass all masking.
EOT
  type        = list(string)
  default     = []
}
