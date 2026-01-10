using './xerox.bicep'

// ============================================================================
// PARAMETERS FOR XEROX WORKLOAD - ACCEPTANCE ENVIRONMENT
// ============================================================================
// Customer: t99
// Workload: xerox
// Environment: Acceptance (a)
// Region: West Europe (weu)
// Generated: 2026-01-09
// ============================================================================

param location = 'westeurope'

// Network Configuration
param vnetAddressSpace = '172.16.10.0/24'
param subnetAddressPrefix = '172.16.10.0/28'

// Virtual Machine Configuration
param vmSize = 'Standard_D2s_v3'

// Admin Credentials
// SECURITY NOTE: Use Azure Key Vault references in production
// Example: adminUsername = getSecret('subscriptionId', 'resourceGroup', 'keyVaultName', 'secretName')
param adminUsername = 'azureadmin'
param adminPassword = 'CHANGE_ME_USE_KEY_VAULT'

// Data Disk Configuration
// Set to 0 for no data disk, or specify size in GB (e.g., 128, 256, 512)
param dataDiskSizeGB = 0

// Mandatory Resource Tags
param tags = {
  Environment: 'Acceptance'
  CostCenter: 'TO_BE_DEFINED'
  Owner: 'TO_BE_DEFINED'
  ManagedBy: 'Bicep'
  Workload: 'xerox'
  Criticality: 'TO_BE_DEFINED'
}
