
resource "azurerm_virtual_network" "ensgwhub" {
  name                = "${local.gateway_name}-vnet"
  location            = local.region
  resource_group_name = local.resource_group_name
  address_space       = local.gateway_vnet_cidr


  dns_servers = [local.DNS_IP]

  tags = local.tags

  lifecycle {
    ignore_changes = all
  }
}



resource "azurerm_subnet" "appgw-private" {
  name                 = "appgw-private"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.ensgwhub.name
  address_prefixes     = [local.gateway_subnet_appgw_private]

  delegation {
    name = "delegation"

    service_delegation {
      name = "Microsoft.Network/applicationGateways"
    }
  }

  lifecycle {
    ignore_changes = all
  }
}

# This is an NSG for an Application Gateway private deployment
resource "azurerm_network_security_group" "ensgw-private" {
  name                = "${local.gateway_name}-private-nsg"
  location            = local.region
  resource_group_name = local.resource_group_name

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

  lifecycle {
    ignore_changes = all
  }
}


resource "azurerm_subnet_network_security_group_association" "appgw_private_nsg" {
  subnet_id                 = azurerm_subnet.appgw-private.id
  network_security_group_id = azurerm_network_security_group.ensgw-private.id
}





