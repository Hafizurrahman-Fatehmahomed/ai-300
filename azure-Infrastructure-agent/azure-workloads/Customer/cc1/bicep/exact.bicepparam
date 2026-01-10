using './exact.bicep'

param location = 'westeurope'
param vnetAddressSpace = '10.10.0.0/24'
param subnetAddressPrefix = '10.10.0.0/24'
param vmSize = 'Standard_D2s_v3'
param adminUsername = 'azureadmin'
param adminPassword = 'CHANGE_ME_SECURE_PASSWORD'
param dataDiskSizeGB = 128
param tags = {
  Environment: 'Production'
  CostCenter: 'TO_BE_DEFINED'
  Owner: 'AppsTeam'
  ManagedBy: 'Bicep'
  Workload: 'exact'
  Criticality: 'Medium'
}
