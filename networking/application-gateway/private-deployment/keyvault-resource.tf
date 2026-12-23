
resource "azurerm_key_vault" "kv" {
	name                          = "${local.gateway_prefix}-kv"
	location                      = azurerm_resource_group.rg.location
	resource_group_name           = azurerm_resource_group.rg.name
	tenant_id                     = data.azurerm_client_config.current.tenant_id
	sku_name                      = "standard"
	rbac_authorization_enabled    = true


    # In a LAB setting, we turn public_network_access_enabled to true
    # so that the deployment can access the Key Vault
    # to create the needed certificate
    #   ---- However ----
    # In production, this should be set to false
    # and access should be provided via private endpoints
	public_network_access_enabled = true



    # The Local Deployer IP must also be given network access
    # as both the App Gateway and the Deployment system must be able to access
    # the Certificate
    network_acls {
      default_action = "Deny"
      bypass         = "AzureServices"
      ip_rules       = [local.LAB_DEPLOYER_IP]
    }


    # In a LAB setting, we turn soft_delete_retention_days  to a low number, ex 7
    # because the deployment will be deleted and recreated often
    #   ---- However ----
    # In production, this should be increased
    # to match your production requirements
	soft_delete_retention_days    = 7


    tags = local.tags
}


