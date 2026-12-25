targetScope = 'resourceGroup'

@description('Azure region for the network resources')
param location string = resourceGroup().location

@description('Virtual network name')
param vnetName string = 'vnet-managed-identity-lab'

@description('Subnet name')
param subnetName string = 'snet-vm'

@description('Network Security Group name')
param nsgName string = 'nsg-managed-identity-lab'

@description('Address space for the virtual network')
param addressPrefix string = '10.20.0.0/16'

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgName
  location: location
  properties: {
    securityRules: []
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  properties: {
    privateEndpointVNetPolicies: 'Disabled'
    addressSpace: {
      addressPrefixes: [
        addressPrefix
      ]
    }
    subnets: [
      {
        name: subnetName
        properties: {
          defaultOutboundAccess: true
          addressPrefix: '10.20.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
          serviceEndpoints: [
            {
              service: 'Microsoft.KeyVault'
            }
          ]
        }

      }
    ]
  }
}

output vnetId string = vnet.id
output subnetId string = vnet.properties.subnets[0].id
output nsgId string = nsg.id
