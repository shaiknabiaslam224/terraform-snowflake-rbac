output "database_name" {
  value = snowflake_database.this.name
}

output "warehouse_name" {
  value = snowflake_warehouse.transform.name
}

output "roles" {
  value = [for r in snowflake_account_role.this : r.name]
}
