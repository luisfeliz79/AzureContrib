# create a resource group
resource "azurerm_resource_group" "rg" {
  name     = "${local.gateway_prefix}-rg"
  location = local.location

  tags = local.tags
}


data "azurerm_client_config" "current" {}