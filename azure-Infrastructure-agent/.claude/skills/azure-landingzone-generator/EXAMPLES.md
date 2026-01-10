# Azure Landing Zone Generator - Extended Examples

This document provides comprehensive, real-world examples of using the Azure Landing Zone Generator skill.

## Table of Contents

1. [Complete Multi-Subscription Landing Zone](#example-1-complete-multi-subscription-landing-zone)
2. [Hub with FortiGate and VPN](#example-2-hub-with-fortigate-and-vpn)
3. [Identity Spoke with Azure AD DS](#example-3-identity-spoke-with-azure-ad-ds)
4. [Management Spoke with Key Vault](#example-4-management-spoke-with-key-vault)
5. [Application Landing Zone](#example-5-application-landing-zone)
6. [Multi-Region Hub-Spoke](#example-6-multi-region-hub-spoke)
7. [Hybrid Connectivity with ExpressRoute](#example-7-hybrid-connectivity-with-expressroute)

---

## Example 1: Complete Multi-Subscription Landing Zone

### Scenario
Set up a complete landing zone for customer "abc123" with all five subscriptions following CAF best practices.

### Requirements
- Connectivity hub with Azure Firewall and VPN Gateway
- Identity spoke with Azure AD Domain Services
- Management spoke with backup and monitoring
- Security spoke for security tooling
- Application landing zone for workloads
- Production environment
- West Europe region

### Commands

```bash
# Step 1: Initialize repository structure
/azure-landingzone-generator init

# Step 2: Generate all reusable modules
/azure-landingzone-generator modules both

# Step 3: Generate complete landing zone
/azure-landingzone-generator customer abc123 \
  --subscriptions connectivity,identity,management,security,infra-azure \
  --iac both

# Step 4: Validate compliance
/azure-landingzone-generator validate abc123
```

### Generated Structure

```
azure-landingzone-templates/
├── bicep/
│   ├── modules/
│   │   ├── network/
│   │   │   ├── vnet.bicep
│   │   │   ├── subnet.bicep
│   │   │   ├── nsg.bicep
│   │   │   ├── route-table.bicep
│   │   │   └── vnet-peering.bicep
│   │   ├── connectivity/
│   │   │   ├── hub-vnet.bicep
│   │   │   ├── vpn-gateway.bicep
│   │   │   ├── azure-firewall.bicep
│   │   │   └── public-ip.bicep
│   │   ├── security/
│   │   │   ├── keyvault.bicep
│   │   │   ├── private-endpoint.bicep
│   │   │   ├── asg.bicep
│   │   │   └── private-dns-zone.bicep
│   │   ├── identity/
│   │   │   └── aadds.bicep
│   │   ├── backup/
│   │   │   ├── recovery-vault.bicep
│   │   │   └── backup-policy.bicep
│   │   └── compute/
│   │       ├── windows-vm.bicep
│   │       └── linux-vm.bicep
│   └── customers/
│       └── abc123/
│           ├── connectivity/
│           │   ├── connectivity.bicep
│           │   └── connectivity.bicepparam
│           ├── identity/
│           │   ├── identity.bicep
│           │   └── identity.bicepparam
│           ├── management/
│           │   ├── management.bicep
│           │   └── management.bicepparam
│           ├── security/
│           │   ├── security.bicep
│           │   └── security.bicepparam
│           └── infra-azure/
│               ├── infra-azure.bicep
│               └── infra-azure.bicepparam
└── terraform/
    ├── modules/
    │   └── [same module structure as Bicep]
    └── customers/
        └── abc123/
            └── [same customer structure with .tf and .tfvars]
```

### Key Configuration Details

**IP Address Allocation:**
- Connectivity Hub: `10.0.0.0/16`
- Identity: `10.1.0.0/16`
- Management: `10.2.0.0/16`
- Security: `10.3.0.0/16`
- Infra-Azure: `10.10.0.0/16`

**Resource Groups Created:**
- `abc123-rg-connectivity-p-network-weu`
- `abc123-rg-connectivity-p-firewall-weu`
- `abc123-rg-identity-p-network-weu`
- `abc123-rg-identity-p-aadds-weu`
- `abc123-rg-management-p-network-weu`
- `abc123-rg-management-p-backup-weu`
- `abc123-rg-management-p-keyvault-weu`
- `abc123-rg-security-p-network-weu`
- `abc123-rg-infra-azure-p-network-weu`

### Deployment Order

1. **Deploy Connectivity Hub** (no dependencies)
2. **Deploy Identity, Management, Security, Infra-Azure** (parallel - all depend on hub)

```bash
# Deploy connectivity
cd bicep/customers/abc123/connectivity
az deployment sub create \
  --location westeurope \
  --template-file connectivity.bicep \
  --parameters connectivity.bicepparam

# After connectivity is deployed, deploy spokes in parallel
cd ../identity
az deployment sub create --location westeurope --template-file identity.bicep --parameters identity.bicepparam &

cd ../management
az deployment sub create --location westeurope --template-file management.bicep --parameters management.bicepparam &

cd ../security
az deployment sub create --location westeurope --template-file security.bicep --parameters security.bicepparam &

cd ../infra-azure
az deployment sub create --location westeurope --template-file infra-azure.bicep --parameters infra-azure.bicepparam &

wait
```

---

## Example 2: Hub with FortiGate and VPN

### Scenario
Create a connectivity hub with FortiGate firewall (instead of Azure Firewall) and VPN Gateway for hybrid connectivity.

### Command

```bash
/azure-landingzone-generator hub abc123 \
  --firewall fortigate \
  --gateway vpn \
  --iac bicep
```

### Generated connectivity.bicepparam

```bicep
using './connectivity.bicep'

param location = 'westeurope'
param region = 'weu'
param environment = 'p'
param customerCode = 'cc'

param vnetSettings = {
  addressPrefixes: ['10.0.0.0/16']
  subnets: [
    {
      function: 'GatewaySubnet'
      addressPrefix: '10.0.0.0/26'
    }
    {
      function: 'FortiGate-External'
      addressPrefix: '10.0.1.0/26'
    }
    {
      function: 'FortiGate-Internal'
      addressPrefix: '10.0.2.0/26'
    }
    {
      function: 'Management'
      addressPrefix: '10.0.3.0/24'
    }
  ]
  dnsServers: []
}

param fortigateSettings = {
  vmSize: 'Standard_F4s_v2'
  version: '7.4.1'
  licenseType: 'BYOL'
  adminUsername: 'azureadmin'
  zone: '1'
  acceleratedNetworking: true
  publicIpForManagement: true
}

param vpnSettings = {
  sku: 'VpnGw2AZ'
  generation: 'Generation2'
  activeActive: true
  enableBgp: false
  pipVolgnummer: '01'
  gatewayZone: ['1', '2', '3']
}

param vpnGateway = true

param securityRules = [
  {
    name: 'Allow_Inbound_Management'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRange: '443'
      sourceAddressPrefixes: [
        '89.221.186.80/28'  // Management IP range
      ]
      destinationAddressPrefix: '10.0.1.0/26'
      access: 'Allow'
      priority: 1000
      direction: 'Inbound'
    }
  }
  {
    name: 'Allow_VPN_to_Internal'
    properties: {
      protocol: '*'
      sourcePortRange: '*'
      destinationPortRange: '*'
      sourceAddressPrefix: '10.0.0.0/26'
      destinationAddressPrefix: '10.0.2.0/26'
      access: 'Allow'
      priority: 1100
      direction: 'Inbound'
    }
  }
  {
    name: 'DenyAllInbound'
    properties: {
      protocol: '*'
      sourcePortRange: '*'
      destinationPortRange: '*'
      sourceAddressPrefix: '*'
      destinationAddressPrefix: '*'
      access: 'Deny'
      priority: 4096
      direction: 'Inbound'
    }
  }
]

param peerings = []  // Populated after spokes are created
```

### FortiGate Configuration Post-Deployment

After deployment, configure FortiGate:

1. **Access FortiGate:**
   - URL: `https://<fortigate-public-ip>`
   - Initial credentials from Key Vault

2. **Configure Interfaces:**
   - Port1 (external): `10.0.1.4/26` + public IP
   - Port2 (internal): `10.0.2.4/26` (this becomes next-hop for spokes)

3. **Create Firewall Policies:**
   ```
   # Outbound from spokes to Internet
   Source: 10.0.0.0/8
   Destination: all
   Action: Accept
   NAT: Enable

   # VPN to spokes
   Source: 10.0.0.0/26 (VPN clients)
   Destination: 10.0.0.0/8
   Action: Accept

   # Inter-spoke traffic
   Source: 10.0.0.0/8
   Destination: 10.0.0.0/8
   Action: Accept (with inspection)
   ```

4. **Configure Routes:**
   ```
   # Route for spoke networks
   Destination: 10.0.0.0/8
   Gateway: 10.0.2.1 (Azure default gateway)
   Interface: port2
   ```

---

## Example 3: Identity Spoke with Azure AD DS

### Scenario
Create an identity spoke with Azure AD Domain Services for hybrid identity scenarios.

### Command

```bash
/azure-landingzone-generator spoke abc123 identity --hub-integration --iac both
```

### Generated identity.bicepparam

```bicep
using './identity.bicep'

param location = 'westeurope'
param region = 'weu'
param environment = 'p'
param customerCode = 'cc'
param workload = 'identity'

param vnetSettings = {
  addressPrefixes: ['10.1.0.0/16']
  subnets: [
    {
      function: 'AADDS'
      addressPrefix: '10.1.0.0/24'
      serviceEndpoints: []
    }
    {
      function: 'DomainControllers'
      addressPrefix: '10.1.1.0/24'
    }
  ]
  dnsServers: ['10.1.0.4', '10.1.0.5']  // AADDS DNS servers
}

param hubData = {
  resourceGroupName: 'abc123-rg-connectivity-p-network-weu'
  vnetName: 'abc123-vnet-connectivity-p-weu-01'
  subscriptionId: '<connectivity-subscription-id>'
  networkId: '/subscriptions/<connectivity-sub>/resourceGroups/abc123-rg-connectivity-p-network-weu/providers/Microsoft.Network/virtualNetworks/abc123-vnet-connectivity-p-weu-01'
  remoteAddressSpace: ['10.0.0.0/16']
  firewallIp: '10.0.2.4'  // FortiGate internal IP
}

param remoteVirtualNetworkAddressSpace = '10.0.0.0/16'

// Child AD members that need to communicate with AADDS
param childAdMembersAddressPrefixes = [
  '10.2.0.0/16'  // Management
  '10.10.0.0/16' // Infra-Azure
]

param managementAddressPrefixes = [
  '89.221.186.80/28'  // External management
  '10.2.0.0/16'       // Management spoke
]

// Azure AD Domain Services settings
param DomainName = 'abc123.internal'
param aaddsSku = 'Enterprise'
param aaddsDomainConfigurationType = 'FullySynced'
param aaddsFilteredSync = 'Disabled'
param aaddsSyncScope = 'All'

param aaddsDomainSecuritySettings = {
  ntlmV1: 'Disabled'
  tlsV1: 'Disabled'
  kerberosRc4Encryption: 'Disabled'
  kerberosArmoring: 'Enabled'
}

param aaddsLdapsSettings = {
  ldaps: 'Enabled'
  externalAccess: 'Disabled'
  pfxCertificate: ''  // Provide certificate for LDAPS
  pfxCertificatePassword: ''
}

param aaddsNotificationSettings = {
  notifyGlobalAdmins: 'Enabled'
  notifyDcAdmins: 'Enabled'
  additionalRecipients: [
    'platform-team@abc123.com'
  ]
}

param scomgatewayAddressPrefix = '10.2.0.0/24'  // SCOM in management spoke
```

### Post-Deployment Steps

1. **Wait for AADDS Deployment** (30-60 minutes)
2. **Update DNS Settings** in all spoke VNets to point to AADDS IPs
3. **Configure Password Hash Sync** in Azure AD Connect (if hybrid)
4. **Join VMs to Domain** using AADDS domain name
5. **Create AD Users and Groups** in Azure AD (syncs to AADDS)

---

## Example 4: Management Spoke with Key Vault

### Scenario
Create a management spoke with Key Vault, backup vault, and management VMs.

### Command

```bash
/azure-landingzone-generator spoke abc123 management --hub-integration --iac bicep
```

### Generated management.bicepparam (Excerpt)

```bicep
using './management.bicep'

param location = 'westeurope'
param region = 'weu'
param environment = 'p'
param customerCode = 'cc'
param workload = 'management'

param vnetSettings = {
  addressPrefixes: ['10.2.0.0/16']
  subnets: [
    {
      function: 'Management'
      addressPrefix: '10.2.0.0/24'
    }
    {
      function: 'PrivateEndpoints'
      addressPrefix: '10.2.1.0/24'
      privateEndpointNetworkPolicies: 'Disabled'
    }
    {
      function: 'Backup'
      addressPrefix: '10.2.2.0/24'
    }
  ]
  dnsServers: ['10.1.0.4', '10.1.0.5']  // AADDS DNS
}

param hubData = {
  resourceGroupName: 'abc123-rg-connectivity-p-network-weu'
  vnetName: 'abc123-vnet-connectivity-p-weu-01'
  subscriptionId: '<connectivity-subscription-id>'
  networkId: '/subscriptions/<connectivity-sub>/resourceGroups/abc123-rg-connectivity-p-network-weu/providers/Microsoft.Network/virtualNetworks/abc123-vnet-connectivity-p-weu-01'
  remoteAddressSpace: ['10.0.0.0/16']
  firewallIp: '10.0.2.4'
}

param remoteVirtualNetworkAddressSpace = '10.0.0.0/16'

param beheerserverAddressPrefix = [
  '89.221.186.80/28'
  '10.0.0.0/16'
]

// Management VM configuration
param mgtVm = {
  ipAddress: '10.2.0.10'
  vmSize: 'Standard_D4s_v5'
  volgNummer: '01'
  zone: '1'
  AcceleratedNetworking: true
  dataDisks: [
    {
      lun: 0
      diskSizeGB: 128
      diskType: 'Premium_LRS'
      caching: 'ReadWrite'
    }
  ]
}

param adminUsername = 'azureadmin'
@secure()
param adminPassword = ''  // Provide securely

// Key Vault configuration
param keyVaultIpAddress = '10.2.1.10'

// Storage account for backups/tools
param mgtStorage = {
  pStorageAccountName: 'abc123stmgmtpweu01'
  BlobPublicAccess: false
  AzureServicesDefaultAction: 'Deny'
  pDataLakeEnabled: false
  pContainerNames: [
    'scripts'
    'backups'
    'tools'
  ]
}
```

### Management VM Extensions

The generated template includes these VM extensions:

1. **Azure Monitor Agent** - Metrics and logs
2. **Dependency Agent** - VM Insights
3. **Microsoft Antimalware** - Endpoint protection
4. **Azure Backup Extension** - VM backup
5. **Custom Script Extension** - Initial configuration

---

## Example 5: Application Landing Zone

### Scenario
Create an application landing zone for a three-tier web application.

### Command

```bash
/azure-landingzone-generator spoke abc123 infra-azure --hub-integration --iac both
```

### Customized infra-azure.bicepparam

```bicep
using './infra-azure.bicep'

param location = 'westeurope'
param region = 'weu'
param environment = 'p'
param customerCode = 'cc'
param workload = 'infra-azure'

param vnetSettings = {
  addressPrefixes: ['10.10.0.0/16']
  subnets: [
    {
      function: 'Web'
      addressPrefix: '10.10.0.0/24'
    }
    {
      function: 'App'
      addressPrefix: '10.10.1.0/24'
    }
    {
      function: 'Data'
      addressPrefix: '10.10.2.0/24'
    }
    {
      function: 'AppGateway'
      addressPrefix: '10.10.3.0/27'
    }
    {
      function: 'PrivateEndpoints'
      addressPrefix: '10.10.4.0/24'
      privateEndpointNetworkPolicies: 'Disabled'
    }
  ]
  dnsServers: ['10.1.0.4', '10.1.0.5']
}

param hubData = {
  resourceGroupName: 'abc123-rg-connectivity-p-network-weu'
  vnetName: 'abc123-vnet-connectivity-p-weu-01'
  subscriptionId: '<connectivity-subscription-id>'
  networkId: '/subscriptions/<connectivity-sub>/resourceGroups/abc123-rg-connectivity-p-network-weu/providers/Microsoft.Network/virtualNetworks/abc123-vnet-connectivity-p-weu-01'
  remoteAddressSpace: ['10.0.0.0/16']
  firewallIp: '10.0.2.4'
}

param remoteVirtualNetworkAddressSpace = '10.0.0.0/16'

// Application Security Groups for micro-segmentation
param applicationSecurityGroups = [
  { name: 'web', function: 'web' }
  { name: 'app', function: 'app' }
  { name: 'db', function: 'db' }
]

// NSG rules for three-tier architecture
param securityRules = [
  {
    name: 'Allow_Internet_to_AppGateway'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRanges: ['80', '443']
      sourceAddressPrefix: 'Internet'
      destinationAddressPrefix: '10.10.3.0/27'
      access: 'Allow'
      priority: 1000
      direction: 'Inbound'
    }
  }
  {
    name: 'Allow_AppGateway_to_Web'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRange: '80'
      sourceAddressPrefix: '10.10.3.0/27'
      destinationApplicationSecurityGroups: [
        { id: '<web-asg-id>' }
      ]
      access: 'Allow'
      priority: 1100
      direction: 'Inbound'
    }
  }
  {
    name: 'Allow_Web_to_App'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRange: '8080'
      sourceApplicationSecurityGroups: [
        { id: '<web-asg-id>' }
      ]
      destinationApplicationSecurityGroups: [
        { id: '<app-asg-id>' }
      ]
      access: 'Allow'
      priority: 1200
      direction: 'Inbound'
    }
  }
  {
    name: 'Allow_App_to_DB'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRanges: ['1433', '3306', '5432']
      sourceApplicationSecurityGroups: [
        { id: '<app-asg-id>' }
      ]
      destinationApplicationSecurityGroups: [
        { id: '<db-asg-id>' }
      ]
      access: 'Allow'
      priority: 1300
      direction: 'Inbound'
    }
  }
  {
    name: 'Allow_Management_to_All'
    properties: {
      protocol: 'TCP'
      sourcePortRange: '*'
      destinationPortRange: '3389'
      sourceAddressPrefix: '10.2.0.0/16'
      destinationAddressPrefix: '10.10.0.0/16'
      access: 'Allow'
      priority: 1400
      direction: 'Inbound'
    }
  }
  {
    name: 'DenyAllInbound'
    properties: {
      protocol: '*'
      sourcePortRange: '*'
      destinationPortRange: '*'
      sourceAddressPrefix: '*'
      destinationAddressPrefix: '*'
      access: 'Deny'
      priority: 4096
      direction: 'Inbound'
    }
  }
]

// Web tier VMs
param webVMs = [
  {
    name: 'web01'
    ipAddress: '10.10.0.10'
    vmSize: 'Standard_D2s_v5'
    zone: '1'
  }
  {
    name: 'web02'
    ipAddress: '10.10.0.11'
    vmSize: 'Standard_D2s_v5'
    zone: '2'
  }
]

// App tier VMs
param appVMs = [
  {
    name: 'app01'
    ipAddress: '10.10.1.10'
    vmSize: 'Standard_D4s_v5'
    zone: '1'
  }
  {
    name: 'app02'
    ipAddress: '10.10.1.11'
    vmSize: 'Standard_D4s_v5'
    zone: '2'
  }
]

// Database tier
param databaseVMs = [
  {
    name: 'db01'
    ipAddress: '10.10.2.10'
    vmSize: 'Standard_E4s_v5'
    zone: '1'
    dataDisks: [
      { lun: 0, diskSizeGB: 512, diskType: 'Premium_LRS', caching: 'ReadWrite' }
      { lun: 1, diskSizeGB: 1024, diskType: 'Premium_LRS', caching: 'None' }
    ]
  }
]

// Application Gateway
param appGatewaySettings = {
  sku: 'WAF_v2'
  tier: 'WAF_v2'
  capacity: 2
  enableHttp2: true
  publicIpName: 'abc123-pip-infra-azure-p-weu-01'
  wafMode: 'Prevention'
  wafRuleSetType: 'OWASP'
  wafRuleSetVersion: '3.2'
}
```

---

## Example 6: Multi-Region Hub-Spoke

### Scenario
Deploy landing zones in two regions (West Europe and North Europe) with hub-to-hub connectivity.

### Commands

```bash
# West Europe Hub
/azure-landingzone-generator hub abc123 \
  --firewall azure-firewall \
  --gateway expressroute \
  --iac bicep

# North Europe Hub (separate customer code or region suffix)
/azure-landingzone-generator hub abc123-neu \
  --firewall azure-firewall \
  --gateway expressroute \
  --iac bicep

# West Europe Spokes
/azure-landingzone-generator spoke abc123 identity --hub-integration --iac bicep
/azure-landingzone-generator spoke abc123 management --hub-integration --iac bicep

# North Europe Spokes
/azure-landingzone-generator spoke abc123-neu identity --hub-integration --iac bicep
/azure-landingzone-generator spoke abc123-neu infra-azure --hub-integration --iac bicep
```

### Hub-to-Hub Peering Configuration

After deploying both hubs, configure global VNet peering:

**West Europe Hub → North Europe Hub:**
```bicep
resource hubToHubPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: weuHubVnet
  name: 'weu-to-neu'
  properties: {
    remoteVirtualNetwork: {
      id: neuHubVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}
```

**North Europe Hub → West Europe Hub:**
```bicep
resource hubToHubPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: neuHubVnet
  name: 'neu-to-weu'
  properties: {
    remoteVirtualNetwork: {
      id: weuHubVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}
```

### IP Allocation for Multi-Region

**West Europe (Primary):**
- Connectivity: `10.0.0.0/16`
- Identity: `10.1.0.0/16`
- Management: `10.2.0.0/16`
- Infra-Azure: `10.10.0.0/16`

**North Europe (Secondary):**
- Connectivity: `10.4.0.0/16`
- Identity: `10.5.0.0/16`
- Management: `10.6.0.0/16`
- Infra-Azure: `10.11.0.0/16`

---

## Example 7: Hybrid Connectivity with ExpressRoute

### Scenario
Set up a connectivity hub with ExpressRoute for private connectivity to on-premises datacenter.

### Command

```bash
/azure-landingzone-generator hub abc123 \
  --firewall azure-firewall \
  --gateway expressroute \
  --iac bicep
```

### ExpressRoute Configuration

**Generated Parameters:**
```bicep
param expressRouteSettings = {
  sku: 'ErGw3AZ'  // ErGw1AZ, ErGw2AZ, ErGw3AZ
  tier: 'Standard'  // Standard, Premium
  family: 'MeteredData'  // MeteredData, UnlimitedData
  allowVpnAndErCoexistence: false
  zones: ['1', '2', '3']
}

param expressRouteCircuitSettings = {
  serviceProviderName: 'Equinix'
  peeringLocation: 'Amsterdam'
  bandwidthInMbps: 1000
  circuitAuthorizationKey: ''  // From ExpressRoute provider
}
```

### Post-Deployment Steps

1. **Create ExpressRoute Connection:**
```bash
az network vpn-connection create \
  --resource-group abc123-rg-connectivity-p-network-weu \
  --name ER-Connection-OnPrem \
  --vnet-gateway1 abc123-ergw-connectivity-p-weu \
  --express-route-circuit2 <circuit-resource-id> \
  --authorization-key <auth-key>
```

2. **Configure On-Premises Routes:**
   - Advertise on-premises subnets via BGP
   - Typically: `192.168.0.0/16` or `172.16.0.0/12`

3. **Update Spoke Route Tables:**
```bicep
{
  name: 'Route-to-OnPremises'
  properties: {
    addressPrefix: '192.168.0.0/16'
    nextHopType: 'VirtualNetworkGateway'  // Traffic flows through ER Gateway
  }
}
```

4. **Verify Connectivity:**
```bash
# From Azure VM to on-premises
ping 192.168.1.10

# Check BGP routes
az network vnet-gateway list-learned-routes \
  --resource-group abc123-rg-connectivity-p-network-weu \
  --name abc123-ergw-connectivity-p-weu
```

---

## Summary

These examples demonstrate the flexibility and power of the Azure Landing Zone Generator skill:

- **Example 1**: Complete multi-subscription setup
- **Example 2**: FortiGate NVA integration
- **Example 3**: Azure AD Domain Services deployment
- **Example 4**: Management spoke with Key Vault and backup
- **Example 5**: Three-tier application architecture
- **Example 6**: Multi-region deployment
- **Example 7**: Hybrid connectivity with ExpressRoute

All generated code follows CAF principles, uses modular design, and maintains production-grade quality.

For module-specific details, see [REFERENCE.md](./REFERENCE.md).
