param(
    [Parameter(Mandatory)]
    [string]$clientCode,

    [Parameter(Mandatory)]
    [ValidateSet("Primary","Secondary")]
    [string]$WebAppType,

    [string]$PrimaryAppServicePlan,
    [string]$SecondaryAppServicePlan,

    [Parameter(Mandatory)]
    [string]$logStorageSasUrl,   # Use (4_GENERATE_WEBAPP_CONTAINER_SAS_URL.ps1) to generate

    [Parameter(Mandatory)]
    [string]$resourceGroup
)


if ($WebAppType -eq "primary" -and [string]::IsNullOrWhiteSpace($PrimaryAppServicePlan)) {
    throw "You selected 'primary' but did NOT provide -PrimaryAppServicePlan."
}

if ($WebAppType -eq "secondary" -and [string]::IsNullOrWhiteSpace($SecondaryAppServicePlan)) {
    throw "You selected 'secondary' but did NOT provide -SecondaryAppServicePlan."
}

# Pick correct plan
$AppServicePlanName = if ($WebAppType -eq "primary") {
    $PrimaryAppServicePlan
} else {
    $SecondaryAppServicePlan
}

$location = Get-AzAppServicePlan -Name $AppServicePlanName | Select-Object -ExpandProperty Location


Write-Host "Using App Service Plan: $AppServicePlanName" -ForegroundColor Cyan

# --- DEPLOY BICEP ---------------------------------------------------

New-AzResourceGroupDeployment `
        -ResourceGroupName $resourceGroup `
        -TemplateFile "./1_WEBAPP_CREATE.bicep" `
        -Name "WebAppDeploy_$WebAppType" `
        -clientCode $clientCode `
        -appServicePlan $AppServicePlanName `
        -WebAppType $WebAppType `
        -logStorageSasUrl $logStorageSasUrl `
        -appServiceLocation $location

Write-Host "✅ Deployment submitted." -ForegroundColor Green