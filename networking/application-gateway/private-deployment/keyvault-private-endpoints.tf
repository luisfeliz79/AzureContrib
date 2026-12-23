resource "azurerm_subnet" "keyvault_endpoints" {
	name                 = "endpoints"
	resource_group_name  = azurerm_resource_group.rg.name
	virtual_network_name = azurerm_virtual_network.vnet.name
	address_prefixes     = [local.keyvault_subnet_endpoints]
}

resource "azurerm_private_dns_zone" "keyvault" {
	name                = "privatelink.vaultcore.azure.net"
	resource_group_name = azurerm_resource_group.rg.name

    tags = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "keyvault" {
	name                  = "${azurerm_key_vault.kv.name}-vnet-link"
	private_dns_zone_id   = azurerm_private_dns_zone.keyvault.id
	virtual_network_id    = azurerm_virtual_network.vnet.id
}

resource "azurerm_private_endpoint" "keyvault" {
	name                = "${azurerm_key_vault.kv.name}-pe"
	location            = azurerm_resource_group.rg.location
	resource_group_name = azurerm_resource_group.rg.name
	subnet_id           = azurerm_subnet.keyvault_endpoints.id

	private_service_connection {
		name                           = "${azurerm_key_vault.kv.name}-connection"
		private_connection_resource_id = azurerm_key_vault.kv.id
		subresource_names              = ["vault"]
		is_manual_connection           = false
	}

	private_dns_zone_group {
		name                 = "default"
		private_dns_zone_ids = [azurerm_private_dns_zone.keyvault.id]
	}

    tags = local.tags
}