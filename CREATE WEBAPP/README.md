W5 Azure Web App Deployment (PowerShell + Bicep)

The <1_CREATE_WEBAPP.ps1> script deploys an Azure Web App using a PowerShell wrapper and a Bicep template.
The script selects the correct App Service Plan (Primary/Secondary), detects its region, and runs the Bicep deployment.



Requirements

- PowerShell 7+ or Windows PowerShell 5.1

- Az module

- Contributor access to the resource group

- Existing App Service Plan (primary and Secondary)

- Valid SAS URL



Sample Usage 

1. First Authenticate using: Connect-AzAccount
2. Secondly ensure you are in the right subscription using: Set-AzContext -SubscriptionObject "Subscrption id goes here"

- Primary webapp deployment:

.\deploy-webapp.ps1 -clientCode "ABC" -WebAppType "Primary" -PrimaryAppServicePlan "asp-prod-primary" -logStorageSasUrl "<SAS>" -resourceGroup "rg-apps"

- Secondary webapp deployment:

.\deploy-webapp.ps1 -clientCode "ABC" -WebAppType "Secondary" -SecondaryAppServicePlan "asp-prod-secondary" -logStorageSasUrl "<SAS>" -resourceGroup "rg-apps"






Parameters (Script)

clientCode – Used to form Web App name (w5<clientCode>)

WebAppType – Primary or Secondary

PrimaryAppServicePlan – Required if Primary

SecondaryAppServicePlan – Required if Secondary

logStorageSasUrl – SAS URL for logs & backups (you can use the 4_GENERATE_WEBAPP_CONTAINER_SAS_URL.ps1 to generate for the storage account you wish to use for logging)

resourceGroup – Target Resource group






What the Bicep Template Configures

- Creates Web App w5<clientCode> in the App Service Plan’s region

- Enables FTPS, HTTP/2, detailed errors

- Sets virtual directories (/, /W5DataServer, /webapi, /portal)

- Sends HTTP logs to Blob Storage via SAS

- Retains logs for 14 days

- (Primary only) Enables daily backups with 14-day retention

- Outputs Web App name





