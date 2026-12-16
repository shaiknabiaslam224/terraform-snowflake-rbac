variable "environment" {
  type = string
}

variable "warehouse_size" {
  type = string
}

variable "auto_suspend_seconds" {
  type = number
}

variable "monthly_credit_quota" {
  type = number
}

variable "schemas" {
  type = list(string)
}
