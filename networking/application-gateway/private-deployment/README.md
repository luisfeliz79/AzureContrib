# Application Gateway Private Deployment

With Application Gateway private deployment, the gateway only has a Private frontend IP and no Public IP Resource attached to it. In this mode, the Gateway can support Standard V2 and WAF V2 configurations, and access Key Vault TLS Certificates using Private endpoints, which enables customers to meet regulatory and compliance requirements.

> Note: DDoS protection, and Private Link are **not** available on this mode.


## Requirements for Application Gateway Deployment

- The subscription must be enabled to support Private deployment, by enabling the `EnableApplicationGatewayNetworkIsolation` feature. 

- When this feature is enabled in a subscriptions, any Application Gateway deployment must be deployed in a subnet that has a delegation for `Microsoft.Network/applicationGateways`.   See example here [vnets.tf](./vnets.tf)

- An appropiately sized subnet that can hold all of the Application Gateway instances. To calculate how many IPs you will need, use this guide

    - 1x IP for the Private FrontEnd
    - 1x IP per Gateway Instance (default is 2, and max is 125)
    - 5x per subnet is used by the Azure SDN

    So an Application Gateway scaled to 120 Instances would require

    - 1x FrontEnd IP
    - 120x Instance IPs
    - 5x Azure SDN per subnet
    ---
    - 126x IP addresses, which requires a /25 Subnet Prefix size


## Requirements for sourcing TLS Certificates from Key Vault

- The Key Vault must be reachable over Private endpoints (this includes ensuring routing via VNET peering or a Firewall, and also DNS resolution of the Private Link DNS zones for Key Vault)
- The Application Gateway User Assigned Managed Identity must be provided RBAC role `Key Vault Secrets User` (not certificate) so that it can pull the appropiate data. See an example here [managed-identity.tf](./managed-identity.tf)


## Enabling the `EnableApplicationGatewayNetworkIsolation` feature

### Show Current status
```poweshell
az account set -s "<subscription-id>"

az feature show --name EnableApplicationGatewayNetworkIsolation --namespace Microsoft.Network
```


### Register the feature
```powershell

az account set -s "<subscription-id>"

az feature register --name EnableApplicationGatewayNetworkIsolation --namespace Microsoft.Network

# The next line is needed to propagate the changes faster
az provider register -n Microsoft.Network


```

### Unregister the feature
```powershell

az account set -s "<subscription-id>"

az feature unregister --name EnableApplicationGatewayNetworkIsolation --namespace Microsoft.Network

# The next line is needed to propagate the changes faster
az provider register -n Microsoft.Network
```


