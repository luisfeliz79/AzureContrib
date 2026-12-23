


resource "azurerm_application_gateway" "gw1" {
  name                = local.name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  zones = ["1", "2", "3"]

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 2
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.appgw_identity.id]
  }

  gateway_ip_configuration {
    name      = "gateway-vnet-config"
    subnet_id = azurerm_subnet.app-gateway.id
  }

  frontend_ip_configuration {
    name                          = local.frontend_ip_configuration_name
    private_ip_address            = local.private_ip_address
    private_ip_address_allocation = "Static"
    subnet_id                     = azurerm_subnet.app-gateway.id
  }

  backend_address_pool {
    name         = local.backend_address_pool_name
    ip_addresses = local.default_backend_ips
  }


  # Begins HTTP(80) Setup
  frontend_port {
    name = local.http_port_name
    port = 80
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
    name                           = local.http_listener_name
    frontend_ip_configuration_name = local.frontend_ip_configuration_name
    frontend_port_name             = local.http_port_name
    protocol                       = "Http"
  }
  
  request_routing_rule {
    name                       = local.http_request_routing_rule_name
    priority                   = 9
    rule_type                  = "Basic"
    http_listener_name         = local.http_listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.http_setting_name
  }


  # HTTPS configuration

  frontend_port {
    name = local.https_port_name
    port = 443
  }

  backend_http_settings {
    name                  = local.https_setting_name
    cookie_based_affinity = "Disabled"
    path                  = "/path1/"
    port                  = 443
    protocol              = "Https"
    request_timeout       = 60
  }

  ssl_certificate {
    name                = local.https_certificate_name
    key_vault_secret_id = azurerm_key_vault_certificate.self_signed.versionless_secret_id
    # data = filebase64(local.certDataString)
    # password = local.certPwd    

  }

  # Default SSL POLICY
  # This is used when a listener does not have a specific SSL profile assigned
  ssl_policy {
    policy_type = "CustomV2"
    min_protocol_version = "TLSv1_3"
  }

  
  # Create a TLS 1.3+ profile
  # This can be assigned per listener to enforce TLS 1.3+ only
  ssl_profile {
    name = "TLSv1_3Only"
    ssl_policy {
      policy_type = "CustomV2"
      min_protocol_version = "TLSv1_3"
    }
  }

  http_listener {
    name                           = local.https_listener_name
    frontend_ip_configuration_name = local.frontend_ip_configuration_name
    frontend_port_name             = local.https_port_name
    protocol                       = "Https"
    require_sni                    = false
    ssl_certificate_name           = local.https_certificate_name
    ssl_profile_name               = "TLSv1_3Only"


  }

  # Configure the Default TLS Profile
 


  request_routing_rule {
    name                       = local.https_request_routing_rule_name
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = local.https_listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.https_setting_name
  }

}

