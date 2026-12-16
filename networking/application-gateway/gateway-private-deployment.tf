locals {
  

  gateway_name                 = "appgw"
  resource_group_name          = "rg-appgw"
  region                       = "eastus"
  gateway_vnet_cidr            = ["10.0.0.0/16"]
  gateway_subnet_appgw_private = "10.0.1.0/24"
  frontend_ip_address           = "10.0.1.4"
  default_backend_ips           = ["10.20.1.5"]
  DNS_IP                       = "x.x.x.x"
  tags = {
    environment = "dev"
  }

  backend_address_pool_name      = "default-beap"
  frontend_port_name             = "default-feport"
  frontend_ip_configuration_name = "default-feip"
  http_setting_name              = "default-be-htst"
  listener_name                  = "default-httplstn"
  request_routing_rule_name      = "default-rqrt"
  redirect_configuration_name    = "default-rdrcfg"
}




resource "azurerm_application_gateway" "gw1" {
  name                = local.gateway_name
  resource_group_name = local.resource_group_name
  location            = local.region

  zones = ["1", "2", "3"]

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"    
    capacity = 2
  }

  gateway_ip_configuration {
    name      = "gateway-vnet-config"
    subnet_id = azurerm_subnet.appgw-private.id
  }

  frontend_port {
    name = local.frontend_port_name
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_configuration_name
    private_ip_address   = local.frontend_ip_address
    private_ip_address_allocation = "Static"
    subnet_id = azurerm_subnet.appgw-private.id

  }

  backend_address_pool {
    name = local.backend_address_pool_name
    ip_addresses = local.default_backend_ips
  }

  backend_http_settings {
    name                  = local.http_setting_name
    cookie_based_affinity = "Disabled"
    path                  = "/path1/"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_configuration_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.request_routing_rule_name
    priority                   = 9
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.http_setting_name
  }
}