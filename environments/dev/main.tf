terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.0"
    }
  }

  # Uncomment and configure to store state remotely (recommended for teams)
  # backend "gcs" {
  #   bucket = "your-terraform-state-bucket"
  #   prefix = "bq-column-security/dev"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# -------------------------------------------------------
# Column Security Module
# Provisions taxonomy, policy tags, masking policies
# and all IAM bindings.
# -------------------------------------------------------

module "column_security" {
  source = "../../modules/column_security"

  project_id            = var.project_id
  region                = var.region
  taxonomy_display_name = "Data Governance"

  email_masked_reader_members        = var.email_masked_reader_members
  salary_masked_reader_members       = var.salary_masked_reader_members
  email_fine_grained_reader_members  = var.email_fine_grained_reader_members
  salary_fine_grained_reader_members = var.salary_fine_grained_reader_members
}

# -------------------------------------------------------
# BigQuery Dataset
# -------------------------------------------------------

resource "google_bigquery_dataset" "raw_tf" {
  dataset_id  = "raw_tf"
  location    = var.region
  description = "Raw data layer"

  # Prevent accidental deletion of the dataset (and all its tables).
  # Set to true once the dataset is confirmed working.
  delete_contents_on_destroy = false
}

# -------------------------------------------------------
# BigQuery Table: users
# Policy tags are embedded directly in the schema,
# linking columns to the taxonomy created above.
# -------------------------------------------------------

resource "google_bigquery_table" "users" {
  dataset_id          = google_bigquery_dataset.raw_tf.dataset_id
  table_id            = "users"
  description         = "User master table — email and salary are protected by column-level security"
  deletion_protection = false # Set to true in production

  schema = jsonencode([
    {
      name        = "user_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Unique user identifier — public"
    },
    {
      name        = "full_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "User full name — public"
    },
    {
      name        = "email"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "User email address — SHA256-masked for Masked Readers"
      policyTags = {
        names = [module.column_security.pii_email_policy_tag_id]
      }
    },
    {
      name        = "salary"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Annual salary — NULL for Masked Readers, blocked for everyone else"
      policyTags = {
        names = [module.column_security.confidential_salary_policy_tag_id]
      }
    }
  ])

  depends_on = [module.column_security]
}

# -------------------------------------------------------
# BigQuery Dataset IAM: Data Viewer
# Grants table-level read access. Column-level security
# (policy tags) then further restricts what they see.
# -------------------------------------------------------

resource "google_bigquery_dataset_iam_member" "data_viewers" {
  for_each = toset(concat(
    var.email_masked_reader_members,
    var.salary_masked_reader_members,
    var.email_fine_grained_reader_members,
    var.salary_fine_grained_reader_members
  ))

  dataset_id = google_bigquery_dataset.raw_tf.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = each.value
}

# Also grant BigQuery Job User so they can actually run queries
resource "google_project_iam_member" "bq_job_users" {
  for_each = toset(concat(
    var.email_masked_reader_members,
    var.salary_masked_reader_members,
    var.email_fine_grained_reader_members,
    var.salary_fine_grained_reader_members
  ))

  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = each.value
}

# -------------------------------------------------------
# Audit Logging
# Enables Data Access logs for BigQuery so you can track
# who queried which columns and when.
# -------------------------------------------------------

resource "google_project_iam_audit_config" "bigquery_audit" {
  project = var.project_id
  service = "bigquery.googleapis.com"

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}
