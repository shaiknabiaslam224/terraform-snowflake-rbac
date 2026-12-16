# One Snowflake environment: database, schemas, warehouse, resource monitor,
# and a least-privilege role model (LOADER, TRANSFORMER, ANALYST).

terraform {
  required_providers {
    snowflake = {
      source                = "snowflakedb/snowflake"
      configuration_aliases = [snowflake.sysadmin, snowflake.securityadmin, snowflake.accountadmin]
    }
  }
}
