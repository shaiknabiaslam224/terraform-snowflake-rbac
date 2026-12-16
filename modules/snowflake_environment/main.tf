locals {
  prefix = upper(var.environment)
  roles  = toset(["LOADER", "TRANSFORMER", "ANALYST"])
}

# ---------- Objects (SYSADMIN) ----------

resource "snowflake_database" "this" {
  provider                    = snowflake.sysadmin
  name                        = "${local.prefix}_CLAIMS"
  data_retention_time_in_days = local.prefix == "PROD" ? 7 : 1
  comment                     = "Managed by Terraform"
}

resource "snowflake_schema" "this" {
  for_each = toset(var.schemas)
  provider = snowflake.sysadmin
  database = snowflake_database.this.name
  name     = each.value
}

# Resource monitors are account-level objects: created by ACCOUNTADMIN, then
# SYSADMIN is allowed to attach it to the warehouse it owns.
resource "snowflake_resource_monitor" "this" {
  provider        = snowflake.accountadmin
  name            = "${local.prefix}_MONITOR"
  credit_quota    = var.monthly_credit_quota
  notify_triggers = [80]
  suspend_trigger = 100
}

resource "snowflake_grant_privileges_to_account_role" "monitor_to_sysadmin" {
  provider          = snowflake.accountadmin
  account_role_name = "SYSADMIN"
  privileges        = ["MONITOR", "MODIFY"]

  on_account_object {
    object_type = "RESOURCE MONITOR"
    object_name = snowflake_resource_monitor.this.name
  }
}

resource "snowflake_warehouse" "transform" {
  provider            = snowflake.sysadmin
  name                = "${local.prefix}_TRANSFORM_WH"
  warehouse_size      = var.warehouse_size
  auto_suspend        = var.auto_suspend_seconds
  auto_resume         = true
  initially_suspended = true
  resource_monitor    = snowflake_resource_monitor.this.name
  comment             = "Managed by Terraform"

  depends_on = [snowflake_grant_privileges_to_account_role.monitor_to_sysadmin]
}
