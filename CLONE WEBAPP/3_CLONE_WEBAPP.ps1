param(
    [string]$DestinationResourceGroup,
    [string]$SourceWebAppName,
    [string]$SourceWebAppResourceGroup,
    [string]$TargetWebAppName,    
    [string]$TargetAppServicePlan,
    [string]$LogStorageSasUrl = ""
)

Write-Host "📥 Reading app settings from: $SourceWebAppName ..." -ForegroundColor Cyan

$appSettings = Get-AzWebApp -Name $SourceWebAppName -ResourceGroupName $SourceWebAppResourceGroup | Select-Object -ExpandProperty SiteConfig | Select-Object -ExpandProperty AppSettings

# Get Destination to clone webapp
$ResourceLocation =  Get-AzAppServicePlan -Name $TargetAppServicePlan | Select-Object -ExpandProperty Location 

# Convert to Bicep-friendly format
$appSettingsHash = @{}
foreach ($setting in $appSettings) {
    $appSettingsHash[$setting.Name] = $setting.Value
}


Write-Host "✅ App settings exported to appsettings.json" -ForegroundColor Green

# Deploy Bicep
Write-Host "🚀 Deploying clone using Bicep ..." -ForegroundColor Cyan



New-AzResourceGroupDeployment -ResourceGroupName $DestinationResourceGroup `
                            -TemplateFile "./3_CLONE_BASIC_WEBAPP.bicep" `
                            -targetWebAppName $TargetWebAppName `
                            -targetAppServicePlan $TargetAppServicePlan `
                            -logStorageSasUrl $LogStorageSasUrl `
                            -location $ResourceLocation `
                            -appSettings $appSettingsHash `
                            -sourceWebAppName $SourceWebAppName `
                            -sourceResourceGroup $SourceWebAppResourceGroup 



