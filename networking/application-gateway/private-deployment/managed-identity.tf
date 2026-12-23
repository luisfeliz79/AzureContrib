resource "azurerm_user_assigned_identity" "appgw_identity" {
  name                = "${local.name}-identity"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

# role for Key vault secrets access
resource "azurerm_role_assignment" "appgw_kv_access" {
  principal_id   = azurerm_user_assigned_identity.appgw_identity.principal_id
  role_definition_name = "Key Vault Secrets User"
  scope          = azurerm_key_vault.kv.id
}
