# Role access for the deployer to be able to create certs in Key Vault
resource "azurerm_role_assignment" "deployer_kv_access" {
  principal_id   = data.azurerm_client_config.current.object_id
  role_definition_name = "Key Vault Administrator"
  scope          = azurerm_key_vault.kv.id
}



# Creating a self-signed certificate for LAB purposes
# In production, import a certificate from a Public or Internal Corporate CA
resource "azurerm_key_vault_certificate" "self_signed" {
	name         = "self-signed"
	key_vault_id = azurerm_key_vault.kv.id



	certificate_policy {
		issuer_parameters {
			name = "Self"
		}


		key_properties {
			exportable = true
			key_size   = 2048
			key_type   = "RSA"
			reuse_key  = false
		}

		secret_properties {
			content_type = "application/x-pkcs12"
		}

		x509_certificate_properties {
			key_usage = ["digitalSignature", "keyEncipherment"]
			subject   = "CN=${local.https_certificate_name}"
			validity_in_months = 12

            subject_alternative_names {
                dns_names = ["${local.https_certificate_name}", "internal.contoso.com", "domain.hello.world"]
            }
		}
	}

	depends_on = [
		azurerm_private_endpoint.keyvault,
		azurerm_private_dns_zone_virtual_network_link.keyvault,
        azurerm_role_assignment.deployer_kv_access,
		azurerm_role_assignment.appgw_kv_access
	]
}
