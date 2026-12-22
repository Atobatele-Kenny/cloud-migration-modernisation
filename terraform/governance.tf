resource "azurerm_policy_definition" "locations" {
  name         = "migration-approved-locations"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Audit resources outside approved migration regions"
  policy_rule = jsonencode({
    if = { allOf = [
      { field = "location", notIn = [var.location, "global"] }
    ] }
    then = { effect = "audit" }
  })
}
resource "azurerm_resource_group_policy_assignment" "locations" {
  name                 = "migration-locations"
  resource_group_id    = azurerm_resource_group.workload.id
  policy_definition_id = azurerm_policy_definition.locations.id
}
