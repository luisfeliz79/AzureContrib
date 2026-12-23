locals {
 
  subscription_id                = "xxxxx-xxxx-xxxx-xxxx-xxxxxx"

  LAB_DEPLOYER_IP                = "x.x.x.x"

  location                       = "eastus2"
  resource_group_name            = "rg-appgw-tf"
  gateway_prefix                 = "appgwtf"
  name                           = "${local.gateway_prefix}-gateway"


  gateway_vnet_cidr              = "10.0.0.0/16"
  gateway_subnet_gateway         = "10.0.0.0/24"
  keyvault_subnet_endpoints      = "10.0.1.0/24"
  private_ip_address             = "10.0.0.4"
  default_backend_ips            = []

  tags                           = {
    environment = "dev"
  }


  backend_address_pool_name        = "default-beap"
  frontend_ip_configuration_name   = "default-feip"

  http_port_name                   = "port_80_http"
  http_setting_name                = "port_80_backend_setting"
  http_listener_name               = "port-80-http-listener"
  http_request_routing_rule_name   = "http-request-rule"


  https_port_name                  = "port_443_https"
  https_setting_name               = "port_443_backend_setting"
  https_listener_name              = "port_443_https-listener"
  https_request_routing_rule_name  = "https-request-rule"

  https_certificate_name           = "appgw.domain.xyz"

}



