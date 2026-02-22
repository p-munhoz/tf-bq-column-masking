output "taxonomy_id" {
  description = "Full resource name of the Dataplex taxonomy"
  value       = module.column_security.taxonomy_id
}

output "pii_email_policy_tag_id" {
  description = "Full resource name of the PII - Email policy tag — copy this into your dbt schema.yml"
  value       = module.column_security.pii_email_policy_tag_id
}

output "confidential_salary_policy_tag_id" {
  description = "Full resource name of the Confidential - Salary policy tag — copy this into your dbt schema.yml"
  value       = module.column_security.confidential_salary_policy_tag_id
}

output "dbt_schema_yml_snippet" {
  description = "Ready-to-paste policy_tags block for your dbt schema.yml"
  value       = <<EOT

# Paste this into your dbt schema.yml for any model containing email/salary columns:

models:
  - name: users
    columns:
      - name: email
        policy_tags:
          - "${module.column_security.pii_email_policy_tag_id}"
      - name: salary
        policy_tags:
          - "${module.column_security.confidential_salary_policy_tag_id}"
EOT
}
