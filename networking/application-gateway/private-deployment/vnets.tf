
# Sample Virtual network
resource "azurerm_virtual_network" "vnet" {
    name                        = "${local.gateway_prefix}-vnet"
    location                    = azurerm_resource_group.rg.location
    resource_group_name         = azurerm_resource_group.rg.name
    address_space               = [local.gateway_vnet_cidr]

    tags = local.tags

}


# Sample subnet that will hold the gateway instances
resource "azurerm_subnet" "app-gateway" {
  name                      = "app-gateway"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vnet.name
  address_prefixes          = [local.gateway_subnet_gateway]

    delegation {
      name = "delegation"

      service_delegation {
        name    = "Microsoft.Network/applicationGateways"
      }
    }

}

# Sample NSG for an Application Gateway private deployment
 resource "azurerm_network_security_group" "gw-private" {
   name                        = "${local.gateway_prefix}-private-nsg"
   location                    = azurerm_resource_group.rg.location
   resource_group_name         = azurerm_resource_group.rg.name

   security_rule {
     name                       = "AllowHealthProbes"
     priority                   = 100
     direction                  = "Inbound"
     access                     = "Allow"
     protocol                   = "*"
     source_port_range          = "*"
     destination_port_range     = "*"
     source_address_prefix      = "AzureLoadBalancer"
     destination_address_prefix = "*"
   }

   tags = local.tags

 }


 # Sample association of the NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "gateway_ingress_nsg" {
  subnet_id                 = azurerm_subnet.app-gateway.id
  network_security_group_id = azurerm_network_security_group.gw-private.id
  lifecycle {
    ignore_changes = all
  }
}

