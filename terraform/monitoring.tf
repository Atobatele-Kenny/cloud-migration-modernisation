resource "azurerm_monitor_diagnostic_setting" "database" {
  name                       = "database-observability"
  target_resource_id         = module.data.database_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.audit.id
  enabled_log {
    category = "Errors"
  }
  enabled_log {
    category = "Timeouts"
  }
  enabled_metric {
    category = "AllMetrics"
  }
}
