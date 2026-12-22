variable "subscription_id" { type = string }
variable "tenant_id" { type = string }
variable "prefix" {
  type = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{5,23}$", var.prefix))
    error_message = "Use 6–24 lowercase letters, digits or hyphens, starting with a letter."
  }
}
variable "location" {
  type    = string
  default = "uksouth"
}
variable "enable_gateway" {
  type    = bool
  default = false
}
variable "entra_admin_name" { type = string }
variable "entra_admin_object_id" { type = string }
variable "audit_group_object_id" { type = string }
