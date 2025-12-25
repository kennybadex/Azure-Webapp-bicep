W5 Azure Web App ZIP Deployment Script (PowerShell + Kudu API)

This repository contains a PowerShell script that Copies webapp file to a deployed Azure App Service using Kudu ZIP Deploy.


✔️ Requirements

- PowerShell 5.1 or PowerShell 7+

- Azure PowerShell (Az) module

- Access to the Web App (Contributor or higher)

- A valid published Web App folder




The script:

- Extracts Kudu publishing credentials

- Creates a ZIP package of your published Web App files

- Uploads the package to the Kudu ZIP Deploy endpoint (/api/zipdeploy)

- Triggers an immediate deployment to Azure Web App

This is useful for manual deployments, CI/CD automation, or bulk application updates.




📌 Features

- Deploys Web App content using Kudu ZIP Deploy

- Automatically retrieves Kudu credentials from publishing profile

- Recursively compresses a build/publish folder into a ZIP archive

- Cleans up existing ZIP file before creation

- Uses Basic Auth + REST call for deployment




📁 Script Parameters
Parameter	                Required	                Description

resourceGroup	            Yes	                        Resource group containing the Web App
webAppName	                Yes	                        Name of the target Azure Web App
publishFolderPath	        Yes	                        Folder containing your built/published application files
zipPath	                    Yes	                        File path where the temporary ZIP package will be created



🚀 Sample Usage

1. First Authenticate using: Connect-AzAccount
2. Secondly ensure you are in the right subscription using: Set-AzContext -SubscriptionObject "Subscrption id goes here"

Example folder paths
$publishFolderPath = "C:\Users\Username\Documents\webapp_deploy\"
$zipPath           = "C:\Users\Username\Desktop\webapp_deploy.zip"

3. Run the deployment
.\2_COPY_WEBAPP_ZIP.ps1 `
    -resourceGroup "rg-prod-apps" `
    -webAppName "my-webapp" `
    -publishFolderPath "C:\Users\Username\Documents\webapp_deploy\" `
    -zipPath "C:\Users\Username\Desktop\webapp_deploy.zip"



🔧 How It Works (Summary)

Retrieves the Web App's publishing profile

Extracts Kudu credentials (MSDeploy profile)

Ensures the publish folder path ends with \

Removes any existing ZIP at the destination

Creates a new ZIP file containing all files inside the publish folder

Sends a POST request to: https://<webappname>.scm.azurewebsites.net/api/zipdeploy

Deployment begins immediately in the Kudu engine

📦 Deployment Endpoint

Kudu ZIP Deploy API:

https://<webAppName>.scm.azurewebsites.net/api/zipdeploy


Authentication is performed via HTTP Basic Auth using Kudu username/password retrieved automatically.

