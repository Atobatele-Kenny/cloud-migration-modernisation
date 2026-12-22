terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  subscription_id = var.administration_subscription_id
}
variable "administration_subscription_id" { type = string }
variable "parent_management_group_id" { type = string }
variable "prefix" { type = string }
variable "connectivity_subscription_id" { type = string }
variable "workload_subscription_id" { type = string }
resource "azurerm_management_group" "estate" {
  name                       = "${var.prefix}-estate"
  display_name               = "Migration estate"
  parent_management_group_id = var.parent_management_group_id
}
resource "azurerm_management_group" "platform" {
  name                       = "${var.prefix}-platform"
  display_name               = "Platform"
  parent_management_group_id = azurerm_management_group.estate.id
}
resource "azurerm_management_group" "workloads" {
  name                       = "${var.prefix}-workloads"
  display_name               = "Landing zones"
  parent_management_group_id = azurerm_management_group.estate.id
}
resource "azurerm_management_group_subscription_association" "connectivity" {
  management_group_id = azurerm_management_group.platform.id
  subscription_id     = "/subscriptions/${var.connectivity_subscription_id}"
}
resource "azurerm_management_group_subscription_association" "workload" {
  management_group_id = azurerm_management_group.workloads.id
  subscription_id     = "/subscriptions/${var.workload_subscription_id}"
  lifecycle {
    precondition {
      condition     = var.workload_subscription_id != var.connectivity_subscription_id
      error_message = "Platform and workload subscriptions must be distinct."
    }
  }
}
