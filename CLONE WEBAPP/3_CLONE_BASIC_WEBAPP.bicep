param targetWebAppName string
param targetAppServicePlan string
param logStorageSasUrl string = ''
param appSettings object
param location string
param sourceWebAppName string
param sourceResourceGroup string

// ------------------------------
// Import the existing Web App
// ------------------------------
resource sourceWebApp 'Microsoft.Web/sites@2022-03-01' existing = {
  name: sourceWebAppName
  scope: resourceGroup(sourceResourceGroup)
}

// Read config of existing app
resource sourceConfig 'Microsoft.Web/sites/config@2022-03-01' existing = {
  name: 'web'
  parent: sourceWebApp
}

// ------------------------------
// reuse App Service Plan
// ------------------------------
resource targetPlan 'Microsoft.Web/serverfarms@2022-03-01' existing = {
  name: targetAppServicePlan
}

// create the NEW duplicated Web App
resource targetWebApp 'Microsoft.Web/sites@2022-03-01' = {
  name: targetWebAppName
  location: location
  properties: {
    serverFarmId: targetPlan.id
    siteConfig: {
      // Duplicate runtime & config
      alwaysOn: sourceConfig.properties.alwaysOn
      http20Enabled: sourceConfig.properties.http20Enabled
      ftpsState: sourceConfig.properties.ftpsState
      linuxFxVersion: sourceConfig.properties.linuxFxVersion
      windowsFxVersion: sourceConfig.properties.windowsFxVersion
      defaultDocuments: sourceConfig.properties.defaultDocuments
      virtualApplications: sourceConfig.properties.virtualApplications
      netFrameworkVersion: sourceConfig.properties.netFrameworkVersion
      logsDirectorySizeLimit: sourceConfig.properties.logsDirectorySizeLimit
      detailedErrorLoggingEnabled: sourceConfig.properties.detailedErrorLoggingEnabled
      requestTracingEnabled: sourceConfig.properties.requestTracingEnabled

      // Logging if present
      httpLoggingEnabled: sourceConfig.properties.httpLoggingEnabled
      azureStorageAccounts: sourceConfig.properties.azureStorageAccounts
    }
  }
}

//
// Apply App Settings
//
resource targetAppSettings 'Microsoft.Web/sites/config@2022-03-01' = {
  name: 'appsettings'
  parent: targetWebApp
  properties: appSettings
}

//
// Apply Web Server Logging (optional) 
//
resource targetWebAppLogs 'Microsoft.Web/sites/config@2022-03-01' = if (logStorageSasUrl != '') {
  name: 'logs'
  parent: targetWebApp
  properties: {
    detailedErrorMessages: { enabled: true }
    failedRequestsTracing: { enabled: true }
    httpLogs: {
      azureBlobStorage: {
        enabled: true
        sasUrl: logStorageSasUrl
        retentionInDays: 14
      }
    }
  }
}
