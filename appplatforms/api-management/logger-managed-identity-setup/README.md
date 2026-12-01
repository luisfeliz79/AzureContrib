# Logger Managed Identity Setup for API Management

This guide provides instructions for setting up a logger with managed identity in Azure API Management using both Terraform and REST API.

## Microsoft Public documentation on this subject
https://learn.microsoft.com/en-us/azure/api-management/api-management-howto-app-insights?tabs=rest

## Summarized list of steps

- Enable the Identity on API Management (Security > Managed Identity)
- Assign the identity the "Monitoring Metrics Publisher" role  scope to the app insights
- Using the rest API, create a logger and specify the identityClientId as shown below
- Create a new logger with a different name and then switch your APIs to use the new logger.  This will allow you to have a backout plan.
- Alternatively, update the existing logger by specifying the existing logger name. APIs currently using that logger will automatically use the new configuration.
- As a last step, [disable local authentication](https://learn.microsoft.com/en-us/azure/azure-monitor/app/azure-ad-authentication?tabs=aspnetcore%2Cbicep#disable-local-authentication) on the App insights resource, this will prevent the use of the connection string provided key for ingestion

## If using Terraform
API Management Logger Resource in Terraform
https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management_logger#user_assigned_identity_client_id-1

Application Insights configuration in terraform
https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_insights#local_authentication_enabled-1

## If using REST API
You can use the Azure CLI to make direct REST API calls to manage loggers in API Management. The CLI can be downloaded and installed from here: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux?view=azure-cli-latest&pivots=apt

### Login with Azure CLI
```bash
# To login
az login

# To set the subscription context if needed
az account set --subscription "<subscription-id>"

```

### List loggers

```bash
APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

az rest --method GET --uri "$APIMResourceId/loggers?api-version=2024-05-01"

```


### Get a logger directly
```bash

# Set your API Management Resource ID here
APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
loggerName="apimv1-ai"

az rest --method GET --uri "$APIMResourceId/loggers/$loggerName?api-version=2024-05-01"

```

### Create a new logger

```bash
# Set your API Management Resource ID here
APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
loggerName="apimv1-ai-mi"

# Set the connection string from Application Insights overview screen here
connectionString="<connection string from App Insights overview screen>"

# Set this to SystemAssigned if using System assigned Managed Identity in API Management
identityClientId="SystemAssigned"

# However, if Using a User Assigned Managed identity, then in that case set identityClientId to the client ID of the user assigned identity
# identityClientId="xxxxxxxxx"


## Calculated payload (do not modify)
payload="{\"properties\":{\"loggerType\":\"applicationInsights\",\"description\":\"logger_with_Managed Identity\",\"credentials\":{\"connectionString\":\"$connectionString\",\"identityClientId\":\"$identityClientId\"}}}"

echo $payload

az rest --method PUT --uri "$APIMResourceId/loggers/$loggerName?api-version=2024-05-01" --body "$payload"

```


### Delete a logger
```bash
# Set your API Management Resource ID here
APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
loggerName="apimv1-ai-mi"

# Save the details of the existing logger
az rest --method GET --uri "$APIMResourceId/loggers/$loggerName?api-version=2024-05-01" >> "$loggerName-backup.json"

###############
# NOTE: The logger must not be in use by any APIs
###############


az rest --method DELETE --uri "$APIMResourceId/loggers/$loggerName?api-version=2024-05-01"

```