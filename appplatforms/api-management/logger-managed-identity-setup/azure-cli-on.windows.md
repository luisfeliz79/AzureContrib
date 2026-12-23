# Updated API Management Logger Managed Identity Setup
## Using Azure CLI on Windows

You can use the Azure CLI to make direct REST API calls to manage loggers in API Management. The CLI can be downloaded and installed from here: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows

> Open a PowerShell Window first before running the commands below.

### Login with Azure CLI
```bash
# To login
az login

# To set the subscription context if needed
az account set --subscription "<subscription-id>"

```

### List loggers

```powershell
$APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

az rest --method GET --uri "$APIMResourceId/loggers?api-version=2024-05-01"

```


### Get a logger directly
```powershell

# Set your API Management Resource ID here
$APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
$loggerName="apimv1-ai"

az rest --method GET --uri "$APIMResourceId/loggers/$($loggerName)?api-version=2024-05-01"

```

### Create a new logger

```powershell
# Set your API Management Resource ID here
$APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
$loggerName="apimv1-ai-mi"

# Set the connection string from Application Insights overview screen here
$connectionString="<connection string from App Insights overview screen>"

# Set this to SystemAssigned if using System assigned Managed Identity in API Management
$identityClientId="SystemAssigned"

# However, if Using a User Assigned Managed identity, then in that case set identityClientId to the client ID of the user assigned identity
# $identityClientId="xxxxxxxxx"

$appInsightsId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/microsoft.insights/components/my-app-insights"

## Calculated payload (do not modify)
$payload="{`"properties`":{`"resourceId`":`"$appInsightsId`",`"loggerType`":`"applicationInsights`",`"description`":`"logger_with_Managed Identity`",`"credentials`":{`"connectionString`":`"$connectionString`",`"identityClientId`":`"$identityClientId`"}}}" -replace '"','\"'

Write-host "$payload"

az rest --method PUT --uri "$APIMResourceId/loggers/$($loggerName)?api-version=2024-05-01" --body "$payload"

```


### Delete a logger
```powershell
# Set your API Management Resource ID here
$APIMResourceId="/subscriptions/xxxxx/resourceGroups/my-resource-group/providers/Microsoft.ApiManagement/service/my-apim-service"

# Set the logger name here
$loggerName="apimv1-ai-mi"

# Save the details of the existing logger
az rest --method GET --uri "$APIMResourceId/loggers/$($loggerName)?api-version=2024-05-01" >> "$loggerName-backup.json"

###############
# NOTE: The logger must not be in use by any APIs
###############


az rest --method DELETE --uri "$APIMResourceId/loggers/$($loggerName)?api-version=2024-05-01"

```