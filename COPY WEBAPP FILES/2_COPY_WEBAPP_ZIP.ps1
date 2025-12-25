#THIS VERSION OF THE SCRIPT USES THE KUDU API TO UPLOAD A ZIP PACKAGE TO AZURE WEBAPP VIA ZIP DEPLOY.
#Sample $publishFolderPath = "C:\Users\username\Documents\webapp_deploy\"  (the folder where the published webapp files are located after build)
#Sample $zipPath = "C:\Users\username\Desktop\webapp_deploy.zip"    (the path where the zip package will be created temporarily)

[CmdletBinding()] 
param
(
    [Parameter(Mandatory)] [string] $resourceGroup,
    [Parameter(Mandatory)] [string] $webAppName,
    [Parameter(Mandatory)] [string] $publishFolderPath,
    [Parameter(Mandatory)] [string] $zipPath
)



#Retrieve Kudu publishing profile
$publishingProfile = Get-AzWebAppPublishingProfile -ResourceGroupName $resourceGroup -Name $webAppName

#Extracrt Kudu publishing profile XML
$xml = [xml]$publishingProfile
$kuduProfile = $xml.publishData.publishProfile | Where-Object { $_.publishMethod -eq "MSDeploy" }

$kuduUser = $kuduProfile.userName
$kuduPass = $kuduProfile.userPWD
$kuduUrl  = $kuduProfile.publishUrl.Replace(":443", "")
Write-Host "Kudu URL: $kuduUrl"


Add-Type -AssemblyName System.IO.Compression.FileSystem


# Create ZIP package from publish folder

if (-not $publishFolderPath.EndsWith("\")) { $publishFolderPath += "\" }
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')

# Recursively add all files
Get-ChildItem -Path $publishFolderPath -Recurse -File | ForEach-Object {
    $relativePath = $_.FullName.Substring($publishFolderPath.Length)
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $relativePath)
}

$zip.Dispose()



# Kudu ZIP deploy URL
$zipDeployUrl = "https://$($webAppName).scm.azurewebsites.net/api/zipdeploy"

# Prepare credentials
$pair     = "$kuduUser`:$kuduPass"
$bytes    = [System.Text.Encoding]::ASCII.GetBytes($pair)
$base64   = [System.Convert]::ToBase64String($bytes)
$auth     = "Basic $base64"

# Perform ZIP upload
$headers = @{ Authorization = $auth }

Write-Host "Deploying ZIP package using Kudu..."
Invoke-RestMethod -Uri $zipDeployUrl -Method POST -Headers $headers -InFile $zipPath -ContentType "application/zip"

Write-Host "Deployment triggered!"
