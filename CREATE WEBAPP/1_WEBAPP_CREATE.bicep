param clientCode string

@description('Backup schedule start time in UTC')
param backupStartTime string = utcNow('yyyy-MM-ddTHH:mm:ssZ')

@allowed(['Primary', 'Secondary'])
param WebAppType string

param appServicePlan string

param appServiceLocation string

@description('Storage account SAS URL for App Service logging target container')
param logStorageSasUrl string

// Reference existing App Service Plan
resource WebAppPlan 'Microsoft.Web/serverfarms@2024-04-01' existing = {
  name: appServicePlan
}

// Create Web Apps

resource primaryWebApp 'Microsoft.Web/sites@2022-03-01' = {
  name: '${clientCode}webapp'
  location: appServiceLocation
  properties: {
    serverFarmId: WebAppPlan.id
    siteConfig: {
      ftpsState: 'AllAllowed'
      http20Enabled: true
      detailedErrorLoggingEnabled: true
      logsDirectorySizeLimit: 35
      appSettings: [
        { name: 'WEBSITE_FTP_BASIC_AUTH_PUBLISHING_ENABLED', value: 'true' }
      ]
      virtualApplications: [
        { virtualPath: '/', physicalPath: 'site\\wwwroot' }
        { virtualPath: '/DataServer', physicalPath: 'site\\wwwroot\\DataServer' }
        { virtualPath: '/webapi', physicalPath: 'site\\wwwroot\\webapi' }
        { virtualPath: '/portal', physicalPath: 'site\\wwwroot\\portal' }
      ]
    }
  }
}

// Generate this from the container where the logs should be saved in.

resource webAppLogs 'Microsoft.Web/sites/config@2022-03-01' = {
  parent: primaryWebApp
  name: 'logs'
  properties: {
    applicationLogs: {
      fileSystem: {
        level: 'Information'
      }
    }
    httpLogs: {
      azureBlobStorage: {
        enabled: true
        sasUrl: logStorageSasUrl
        retentionInDays: 14
      }
      fileSystem: {
        retentionInDays: 14
        enabled: false
      }
    }
    failedRequestsTracing: {
      enabled: true
    }
    detailedErrorMessages: {
      enabled: true
    }
  }
}

// Enable Web App backup to storage account with set schedule

resource backup 'Microsoft.Web/sites/config@2022-03-01' = if (WebAppType == 'Primary') {
  parent: primaryWebApp
  name: 'backup'
  properties: {
    enabled: true
    storageAccountUrl: logStorageSasUrl
    backupSchedule: {
      keepAtLeastOneBackup: true
      frequencyInterval: 1
      frequencyUnit: 'Day'
      startTime: backupStartTime
      retentionPeriodInDays: 14
    }
  }
}

output webAppDeploymentName string = primaryWebApp.name
