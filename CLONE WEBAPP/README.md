W5 Azure Web App Cloner (PowerShell + Bicep)

This script clones an existing Azure Web App by copying its configuration, app settings, and optional logging settings, then provisioning a new Web App using a Bicep template.



✔️ Requirements

PowerShell 5.1+ or PowerShell 7+
Azure PowerShell (Az) module
Contributor access to both source + destination resource groups


🚀 What This Script Does

Reads all App Settings from the source Web App
Retrieves the App Service Plan location for the target Web App
Converts settings into Bicep-compatible format
Deploys a new Web App using the Bicep template
Applies: Runtime configuration, Virtual applications, Logging settings, App settings, (Optional) Enables Blob Storage logging when SAS URL is provided



📌 Parameters
Parameter	                    Required	                Description
DestinationResourceGroup	    Yes	                        Resource group where the cloned Web App will be created
SourceWebAppName	            Yes	                        Name of the Web App to clone
SourceWebAppResourceGroup	    Yes	                        Resource group containing the source Web App
TargetWebAppName	            Yes	                        New Web App name
TargetAppServicePlan	        Yes	                        App Service Plan for the new Web App
LogStorageSasUrl	            No	                        SAS URL for optional HTTP logs  (you can use the 4_GENERATE_WEBAPP_CONTAINER_SAS_URL.ps1 to generate for the storage account you wish to use for logging)



🧩 Bicep Deployment

The Bicep template:
- Imports the source Web App
- Reads its runtime config (alwaysOn, HTTP/2, FTPS, .NET/Node/PHP versions, virtual paths, etc.)
- Reuses the existing App Service Plan
- Creates the new Web App with identical configuration
- Applies cloned App Settings
- Optionally configures Azure Blob logging




🚀 Sample Usage

1. First Authenticate using: Connect-AzAccount
2. Secondly ensure you are in the right subscription using: Set-AzContext -SubscriptionObject "Subscrption id goes here"

3. RUN

.\3_CLONE_WEBAPP.ps1 `
    -DestinationResourceGroup "rg-cloned-apps" `
    -SourceWebAppName "prod-api" `
    -SourceWebAppResourceGroup "rg-prod" `
    -TargetWebAppName "prod-api-clone" `
    -TargetAppServicePlan "asp-prod" `
    -LogStorageSasUrl "<optional-sas-url>" (use the 4_GENERATE_WEBAPP_CONTAINER_SAS_URL.ps1 to generate for the storage account you wish to use for logging)

