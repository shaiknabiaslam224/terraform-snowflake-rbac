# ---------- Roles and grants (SECURITYADMIN) ----------

resource "snowflake_account_role" "this" {
  for_each = local.roles
  provider = snowflake.securityadmin
  name     = "${local.prefix}_${each.value}"
  comment  = "Managed by Terraform"
}

# Roll every functional role up to SYSADMIN so admins can manage what they create.
resource "snowflake_grant_account_role" "to_sysadmin" {
  for_each         = local.roles
  provider         = snowflake.securityadmin
  role_name        = snowflake_account_role.this[each.value].name
  parent_role_name = "SYSADMIN"
}

resource "snowflake_grant_privileges_to_account_role" "warehouse_usage" {
  for_each          = local.roles
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this[each.value].name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.transform.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "database_usage" {
  for_each          = local.roles
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this[each.value].name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.this.name
  }
}

# LOADER writes only to RAW.
resource "snowflake_grant_privileges_to_account_role" "loader_raw" {
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this["LOADER"].name
  privileges        = ["USAGE", "CREATE TABLE", "CREATE STAGE", "CREATE PIPE"]

  on_schema {
    schema_name = snowflake_schema.this["RAW"].fully_qualified_name
  }
}

# TRANSFORMER (dbt) reads RAW and builds STAGING and MARTS.
resource "snowflake_grant_privileges_to_account_role" "transformer_schemas" {
  for_each          = toset(["STAGING", "MARTS"])
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this["TRANSFORMER"].name
  privileges        = ["USAGE", "CREATE TABLE", "CREATE VIEW"]

  on_schema {
    schema_name = snowflake_schema.this[each.value].fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "transformer_raw_read" {
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this["TRANSFORMER"].name
  privileges        = ["SELECT"]

  on_schema_object {
    future {
      object_type_plural = "TABLES"
      in_schema          = snowflake_schema.this["RAW"].fully_qualified_name
    }
  }
}

# ANALYST reads MARTS only.
resource "snowflake_grant_privileges_to_account_role" "analyst_marts_usage" {
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this["ANALYST"].name
  privileges        = ["USAGE"]

  on_schema {
    schema_name = snowflake_schema.this["MARTS"].fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "analyst_marts_select" {
  provider          = snowflake.securityadmin
  account_role_name = snowflake_account_role.this["ANALYST"].name
  privileges        = ["SELECT"]

  on_schema_object {
    future {
      object_type_plural = "TABLES"
      in_schema          = snowflake_schema.this["MARTS"].fully_qualified_name
    }
  }
}
