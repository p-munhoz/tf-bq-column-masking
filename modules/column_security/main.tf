# -------------------------------------------------------
# Dataplex Taxonomy
# -------------------------------------------------------
# The taxonomy is the root container for all policy tags.
# It MUST be in the same region as your BigQuery dataset.
# -------------------------------------------------------

resource "google_data_catalog_taxonomy" "this" {
  provider     = google-beta
  project      = var.project_id
  region       = var.region
  display_name = var.taxonomy_display_name
  description  = "Taxonomy for PII and Confidential data — managed by Terraform"

  # Required to enable column-level access control.
  # Without this, policy tags exist but enforce nothing.
  activated_policy_types = ["FINE_GRAINED_ACCESS_CONTROL"]
}

# -------------------------------------------------------
# Policy Tag: PII - Email
# Used for: email addresses
# Behaviour: SHA256-masked for Masked Readers, cleartext
#            for Fine-Grained Readers
# -------------------------------------------------------

resource "google_data_catalog_policy_tag" "pii_email" {
  provider     = google-beta
  taxonomy     = google_data_catalog_taxonomy.this.id
  display_name = "PII - Email"
  description  = "Email addresses — SHA256 masked for non-privileged users"
}

# -------------------------------------------------------
# Policy Tag: Confidential - Salary
# Used for: salary and other financial figures
# Behaviour: NULL (Default Masking Value) for Masked
#            Readers, cleartext for Fine-Grained Readers
# -------------------------------------------------------

resource "google_data_catalog_policy_tag" "confidential_salary" {
  provider     = google-beta
  taxonomy     = google_data_catalog_taxonomy.this.id
  display_name = "Confidential - Salary"
  description  = "Salary data — NULL masked for Masked Readers, blocked for everyone else"
}

# -------------------------------------------------------
# Data Masking Policy: email → SHA256
#
# This defines WHAT a Masked Reader sees when they query
# the email column. Without this policy, even Masked
# Readers would get "Access Denied".
# -------------------------------------------------------

resource "google_bigquery_datapolicy_data_policy" "email_masking" {
  provider         = google-beta
  project          = var.project_id
  location         = var.region
  data_policy_id   = "pii_email_sha256"
  policy_tag       = google_data_catalog_policy_tag.pii_email.name
  data_policy_type = "DATA_MASKING_POLICY"

  data_masking_policy {
    # SHA256 hash — still useful for JOINs and GROUP BY
    # Other options: DEFAULT_MASKING_VALUE (NULL), EMAIL_MASK,
    # LAST_FOUR_CHARS, FIRST_FOUR_CHARS, DATE_YEAR_MASK
    predefined_expression = "SHA256"
  }

  depends_on = [google_data_catalog_policy_tag.pii_email]
}

# -------------------------------------------------------
# Data Masking Policy: salary → NULL
#
# Salary has no legitimate analytical use case as a masked
# value, so we return NULL. Users without Fine-Grained
# Reader will see NULL instead of the actual salary.
# -------------------------------------------------------

resource "google_bigquery_datapolicy_data_policy" "salary_masking" {
  provider         = google-beta
  project          = var.project_id
  location         = var.region
  data_policy_id   = "confidential_salary_null"
  policy_tag       = google_data_catalog_policy_tag.confidential_salary.name
  data_policy_type = "DATA_MASKING_POLICY"

  data_masking_policy {
    predefined_expression = "DEFAULT_MASKING_VALUE" # Returns NULL
  }

  depends_on = [google_data_catalog_policy_tag.confidential_salary]
}

# -------------------------------------------------------
# IAM: Masked Readers (see hashes / NULLs)
#
# These users will see:
#   - email: SHA256 hash string
#   - salary: NULL
# -------------------------------------------------------

resource "google_bigquery_datapolicy_data_policy_iam_member" "email_masked_readers" {
  for_each = toset(var.email_masked_reader_members)

  provider       = google-beta
  project        = var.project_id
  location       = var.region
  data_policy_id = google_bigquery_datapolicy_data_policy.email_masking.data_policy_id
  role           = "roles/bigquerydatapolicy.maskedReader"
  member         = each.value
}

resource "google_bigquery_datapolicy_data_policy_iam_member" "salary_masked_readers" {
  for_each = toset(var.salary_masked_reader_members)

  provider       = google-beta
  project        = var.project_id
  location       = var.region
  data_policy_id = google_bigquery_datapolicy_data_policy.salary_masking.data_policy_id
  role           = "roles/bigquerydatapolicy.maskedReader"
  member         = each.value
}

# -------------------------------------------------------
# IAM: Fine-Grained Readers (see cleartext)
#
# These users will see the raw, unmasked values.
# Grant this only to users who genuinely need it (HR,
# data owners, compliance officers, etc.)
# -------------------------------------------------------

resource "google_data_catalog_policy_tag_iam_member" "email_fine_grained_readers" {
  for_each = toset(var.email_fine_grained_reader_members)

  provider   = google-beta
  policy_tag = google_data_catalog_policy_tag.pii_email.id
  role       = "roles/datacatalog.categoryFineGrainedReader"
  member     = each.value
}

resource "google_data_catalog_policy_tag_iam_member" "salary_fine_grained_readers" {
  for_each = toset(var.salary_fine_grained_reader_members)

  provider   = google-beta
  policy_tag = google_data_catalog_policy_tag.confidential_salary.id
  role       = "roles/datacatalog.categoryFineGrainedReader"
  member     = each.value
}
