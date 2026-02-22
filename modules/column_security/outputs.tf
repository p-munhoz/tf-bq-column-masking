output "taxonomy_id" {
  description = "Full resource name of the Dataplex taxonomy"
  value       = google_data_catalog_taxonomy.this.id
}

output "pii_email_policy_tag_id" {
  description = "Full resource name of the PII - Email policy tag. Use this in BigQuery table schemas and dbt schema.yml."
  value       = google_data_catalog_policy_tag.pii_email.name
}

output "confidential_salary_policy_tag_id" {
  description = "Full resource name of the Confidential - Salary policy tag. Use this in BigQuery table schemas and dbt schema.yml."
  value       = google_data_catalog_policy_tag.confidential_salary.name
}

output "email_masking_policy_id" {
  description = "ID of the email SHA256 masking data policy"
  value       = google_bigquery_datapolicy_data_policy.email_masking.data_policy_id
}

output "salary_masking_policy_id" {
  description = "ID of the salary NULL masking data policy"
  value       = google_bigquery_datapolicy_data_policy.salary_masking.data_policy_id
}
