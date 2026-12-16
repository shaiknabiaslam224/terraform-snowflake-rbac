variable "environment" {
  description = "Environment name, e.g. DEV or PROD. Used as a prefix for every object."
  type        = string

  validation {
    condition     = can(regex("^[A-Z][A-Z0-9_]{1,15}$", var.environment))
    error_message = "environment must be 2-16 uppercase letters, digits or underscores."
  }
}

variable "warehouse_size" {
  description = "Size of the transform warehouse."
  type        = string
  default     = "XSMALL"
}

variable "auto_suspend_seconds" {
  description = "Seconds of inactivity before the warehouse suspends."
  type        = number
  default     = 60
}

variable "monthly_credit_quota" {
  description = "Credit quota for the environment's resource monitor."
  type        = number
  default     = 20
}

variable "schemas" {
  description = "Schemas to create in the environment database."
  type        = list(string)
  default     = ["RAW", "STAGING", "MARTS"]
}
