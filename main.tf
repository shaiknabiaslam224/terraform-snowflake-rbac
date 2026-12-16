module "environment" {
  source = "./modules/snowflake_environment"

  providers = {
    snowflake.sysadmin      = snowflake.sysadmin
    snowflake.securityadmin = snowflake.securityadmin
    snowflake.accountadmin  = snowflake.accountadmin
  }

  environment          = var.environment
  warehouse_size       = var.warehouse_size
  auto_suspend_seconds = var.auto_suspend_seconds
  monthly_credit_quota = var.monthly_credit_quota
  schemas              = var.schemas
}
