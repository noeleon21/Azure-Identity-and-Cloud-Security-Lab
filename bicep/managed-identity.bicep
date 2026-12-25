targetScope = 'resourceGroup'

module network './modules/network.bicep' = {
  name: 'network-deployment'
}

@description('SSH public key used for Linux VM authentication')

param sshPublicKey string

module virtualMachine './modules/virtual-machine.bicep' = {
  name: 'vm-deployment'
  params: {
    sshPublicKey: sshPublicKey
    subnetId: network.outputs.subnetId
  }
}
module keyVault './modules/key-vault.bicep' = {
  name: 'key-vault-deployment'
  params: {
    vmPrincipalId: virtualMachine.outputs.vmPrincipalId
  }
}


output subnetId string = network.outputs.subnetId
output keyVaultName string = keyVault.outputs.keyVaultName
output vmName string = 'vm-managed-identity-lab'
output vmPrincipalId string = virtualMachine.outputs.vmPrincipalId
