
// targetScope = 'resourceGroup'

// @description('Azure region for the monitoring workspace')
// param location string = resourceGroup().location

// @description('Name of the Log Analytics workspace')
// param workspaceName string = 'law-iam-${uniqueString(resourceGroup().id)}'

// @description('Workspace data retention period in days')
// @minValue(30)
// @maxValue(730)
// param retentionInDays int = 30

// resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
//   name: workspaceName
//   location: location
//   properties: {
//     retentionInDays: retentionInDays
//     sku: {
//       name: 'PerGB2018'
//     }
//   }
// }

// output workspaceResourceId string = logAnalytics.id
// output workspaceName string = logAnalytics.name
