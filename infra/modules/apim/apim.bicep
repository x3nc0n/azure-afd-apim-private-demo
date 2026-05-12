// Azure API Management — Developer SKU, Private Endpoint connectivity
// virtualNetworkType must be 'None' when using Private Endpoints.
// Azure blocks PE creation on APIM with 'Internal' VNet type.
// Connectivity: AFD → Private Endpoint → APIM (no VNet integration needed)

@description('Azure region for APIM')
param location string

@description('Resource naming prefix')
param prefix string

@description('Environment name (dev, staging, prod)')
param environment string

@description('APIM publisher email')
param publisherEmail string

@description('APIM publisher name')
param publisherName string

@description('APIM SKU name')
@allowed(['Developer', 'Standard', 'Premium'])
param skuName string = 'Developer'

@description('APIM SKU capacity (units)')
param skuCapacity int = 1

@description('Log Analytics workspace resource ID for diagnostics')
param workspaceId string

@description('Tags to apply to resources')
param tags object = {}

// APIM names must be globally unique — append uniqueString suffix
var uniqueSuffix = uniqueString(resourceGroup().id)
var apimName = '${prefix}-apim-${environment}-${uniqueSuffix}'

resource apimService 'Microsoft.ApiManagement/service@2023-05-01-preview' = {
  name: apimName
  location: location
  tags: tags
  sku: {
    name: skuName
    capacity: skuCapacity
  }
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    publisherEmail: publisherEmail
    publisherName: publisherName
    // Must be 'None' to allow Private Endpoint connectivity.
    // 'Internal' VNet type blocks Private Endpoint creation.
    virtualNetworkType: 'None'
    // NOTE: X-Azure-FDID header validation should be enforced via APIM policy
    // Policy should check: <check-header name="X-Azure-FDID" failed-check-httpcode="403">
    //   <value>{afd-profile-id}</value>
    // </check-header>
  }
}

// Diagnostic settings for APIM (also handled centrally in diagnostic-settings module)
resource apimDiagnosticSettings 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: '${apimName}-diagnostics'
  scope: apimService
  properties: {
    workspaceId: workspaceId
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

@description('Resource ID of the APIM service')
output apimId string = apimService.id

@description('Name of the APIM service')
output apimName string = apimService.name

@description('APIM gateway URL')
output apimGatewayUrl string = apimService.properties.gatewayUrl

@description('System-assigned managed identity principal ID')
output apimPrincipalId string = apimService.identity.principalId
