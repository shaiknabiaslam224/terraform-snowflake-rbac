# Terraform for Snowflake: environments, warehouses and RBAC

Terraform that provisions a complete Snowflake environment (database, schemas, a cost-capped warehouse and a least-privilege role model) the same way for DEV and PROD. Every pull request is validated in GitHub Actions.

> **Independent portfolio project.** Not affiliated with any employer or client. Written with AI-assisted tooling and reviewed by the author.

## What it creates for each environment

| Object | Name (DEV) | Notes |
|---|---|---|
| Database | `DEV_CLAIMS` | Time Travel retention: 1 day in DEV, 7 in PROD |
| Schemas | `RAW`, `STAGING`, `MARTS` | Configurable list |
| Warehouse | `DEV_TRANSFORM_WH` | Auto-suspend, auto-resume, starts suspended |
| Resource monitor | `DEV_MONITOR` | Notifies at 80% of the monthly credit quota, suspends at 100% |
| Roles | `DEV_LOADER`, `DEV_TRANSFORMER`, `DEV_ANALYST` | Rolled up to `SYSADMIN` |

## Access model

```mermaid
flowchart LR
    L[LOADER] -->|create tables, stages, pipes| RAW
    T[TRANSFORMER / dbt] -->|select future tables| RAW
    T -->|create tables and views| STAGING
    T -->|create tables and views| MARTS
    A[ANALYST] -->|select future tables| MARTS
    L & T & A -->|usage| WH[TRANSFORM_WH]
```

Objects are created with a `SYSADMIN` provider alias, roles and grants with a `SECURITYADMIN` alias, and the account-level resource monitor with an `ACCOUNTADMIN` alias. That separation matches Snowflake's recommended role hierarchy.

## Layout

```
versions.tf                        provider pins and the three role-scoped provider aliases
variables.tf / main.tf / outputs.tf  root module
modules/snowflake_environment/     reusable module: main.tf (objects), rbac.tf (roles, grants)
environments/dev.tfvars, prod.tfvars
.github/workflows/ci.yml           fmt, init and validate on every push and PR
```

## Usage

```bash
export SNOWFLAKE_ORGANIZATION_NAME=...  SNOWFLAKE_ACCOUNT_NAME=...
export SNOWFLAKE_USER=TERRAFORM_SVC  SNOWFLAKE_AUTHENTICATOR=SNOWFLAKE_JWT
export SNOWFLAKE_PRIVATE_KEY="$(cat ~/.ssh/snowflake_tf.p8)"

terraform init
terraform plan  -var-file=environments/dev.tfvars
terraform apply -var-file=environments/dev.tfvars
```

Use a separate state (workspace or backend key) for each environment. The service user needs `SYSADMIN`, `SECURITYADMIN` and (for the resource monitor) `ACCOUNTADMIN`. Keep this user dedicated to Terraform.

## Security

- No credentials in code. Key-pair authentication comes from environment variables, and `.gitignore` blocks state files, `.p8` keys and `.env`.
- State can contain object metadata, so store it in an encrypted remote backend with locking (for example S3 + DynamoDB or Terraform Cloud).

## Limitations and next steps

- CI validates syntax and provider schemas. It does not apply against a live account.
- Next: masking and row-access policies for PII columns, network policies, and a plan step against a trial account.

## License

MIT
