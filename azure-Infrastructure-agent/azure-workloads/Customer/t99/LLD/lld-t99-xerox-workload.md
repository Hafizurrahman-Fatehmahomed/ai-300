# Low-Level Design (LLD)
# Azure Spoke Workload: xerox

---

## Document Properties

**Document**: Low-Level Design
**Project**: T99 Azure Workload Infrastructure
**Client**: T99
**Landing Zone**: Workload - xerox
**Version**: 1.0
**Date**: 2026-01-09
**Author**: Azure Infrastructure Agent
**Status**: Draft

### Version History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | 2026-01-09 | Initial version - Generated from Bicep code analysis | Azure Infrastructure Agent |

---

## 1. Introduction

### 1.1 Background

This Low-Level Design (LLD) document describes the technical implementation of the **xerox workload** for customer **T99** in the **Acceptance environment**. The infrastructure is designed as a spoke workload following Azure hub-spoke topology best practices.

This document has been reverse-engineered from the existing Bicep Infrastructure-as-Code templates located at:
- `azure-workloads\Customer\t99\bicep\xerox.bicep`
- `azure-workloads\Customer\t99\bicep\xerox.bicepparam`

### 1.2 Purpose

This document provides detailed technical specifications for the xerox workload infrastructure, including:
- Network configurations and IP addressing
- Virtual machine specifications
- Security configurations (NSGs, access control)
- Resource naming and tagging standards
- Deployment procedures and validation steps

This document is intended for:
- Cloud engineers implementing the infrastructure
- DevOps engineers managing deployments
- Operations teams supporting the workload

### 1.3 Scope

This LLD covers the following components:

**Included**:
- Acceptance Environment (`a`) infrastructure
- Virtual Network (VNet) and subnet configuration
- Network Security Group (NSG) rules
- Windows Server 2022 Virtual Machine
- Network Interface and IP configuration
- Resource tagging and naming conventions

**Excluded**:
- Hub connectivity infrastructure (managed separately)
- Production environment configurations
- Backup and disaster recovery (to be defined)
- Monitoring and alerting integration (to be defined)
- VNet peering to hub (to be configured post-deployment)

### 1.4 Reference Architecture

The xerox workload is deployed as a **spoke VNet** in a hub-spoke topology:

```
Hub VNet (Connectivity - Acceptance)
├── Address Space: 172.16.0.0/23
├── Azure Firewall / NVA
└── Gateway for on-premises connectivity

    └── Peering (To be configured) ───┐
                                       │
                                       ▼
Spoke VNet (xerox - Acceptance)
├── Address Space: 172.16.10.0/24
├── Subnet: t99-sn-app (172.16.10.0/28)
├── VM: t99vmxeroxaweu01 (Windows Server 2022)
└── NSG: t99-nsg-xerox-a-weu-01
```

**DNS Configuration**: Custom DNS servers point to Identity VNet (172.16.2.4, 172.16.2.5)

---

## 2. Design Overview

### 2.1 Landing Zone Context

The **xerox workload** operates as a spoke landing zone in the T99 Azure environment:

- **Environment**: Acceptance (a)
- **Topology**: Hub-Spoke
- **Dependencies**:
  - **Hub VNet** (Connectivity subscription): Provides centralized network services
  - **Identity VNet**: Provides DNS services (172.16.2.4, 172.16.2.5)
  - **Management VNet**: Provides RDP/WinRM access (172.16.3.0/24)

**Traffic Flow**:
- Outbound internet traffic: Routed through hub (to be configured with UDR)
- Management access: From management subnet (172.16.3.0/24)
- DNS resolution: Via Identity VNet DNS servers

### 2.2 Naming and Tagging

All resources follow the T99 naming convention standard:

**Naming Pattern**: `{customerCode}-{resourceType}-{workload}-{environment}-{region}-{sequenceNumber}`

**Examples**:
- Virtual Network: `t99-vnet-xerox-a-weu-01`
- Subnet: `t99-sn-app`
- Virtual Machine: `t99vmxeroxaweu01` (15 chars max for NetBIOS)
- Network Interface: `t99-nic-xerox-a-weu-01`
- Network Security Group: `t99-nsg-xerox-a-weu-01`

**Naming Convention Standard**: [docs/standards/naming-convention.md](../../../docs/standards/naming-convention.md)

### 2.3 Mandatory Tags

All resources are tagged with the following mandatory tags:

| Tag Name | Value | Description |
|----------|-------|-------------|
| **Environment** | `Acceptance` | DTAP environment |
| **CostCenter** | `TO_BE_DEFINED` | Cost allocation code |
| **Owner** | `TO_BE_DEFINED` | Resource owner/team |
| **ManagedBy** | `Bicep` | Infrastructure management method |
| **Workload** | `xerox` | Workload identifier |
| **Criticality** | `TO_BE_DEFINED` | Business criticality level |

**Note**: Tags marked as `TO_BE_DEFINED` must be populated before production deployment.

---

## 3. Subscription Details

### 3.1 Subscription Overview

**Subscription Name**: `t99-sub-xerox-a` (assumed, not defined in code)
**Purpose**: Host the xerox workload in the acceptance environment
**Management Group**: `t99-mg-landingzone` (assumed)
**Owner**: TO_BE_DEFINED
**Region**: West Europe (westeurope)

### 3.2 Resource Groups

The Bicep template targets an existing resource group. The recommended resource group configuration:

| Resource Group Name | Purpose | Region | Naming Pattern |
|---------------------|---------|--------|----------------|
| `t99-rg-xerox-a-network-weu` | Network resources (VNet, NSG) | West Europe | Follows naming standard |
| `t99-rg-xerox-a-compute-weu` | Compute resources (VM, disks) | West Europe | Follows naming standard |

**Note**: The current Bicep template uses `targetScope = 'resourceGroup'`, meaning a resource group must be created before deployment.

---

## 4. Network Configuration

### 4.1 Virtual Network (VNet)

**VNet Specifications**:

| Property | Value |
|----------|-------|
| **Name** | `t99-vnet-xerox-a-weu-01` |
| **Address Space** | `172.16.10.0/24` (256 IPs) |
| **Region** | West Europe (westeurope) |
| **Resource Group** | TO_BE_DEFINED |
| **DNS Servers** | `172.16.2.4`, `172.16.2.5` (Identity VNet) |

**IP Address Allocation**: Follows [IP Addressing Scheme](../../../docs/standards/ip-addressing-scheme.md)
- Acceptance environment uses `172.16.0.0/12` range
- Workload 1 allocation: `172.16.10.0/24`

**Subnets**:

| Subnet Name | Address Prefix | Usable IPs | Purpose | NSG | Route Table |
|-------------|----------------|------------|---------|-----|-------------|
| `t99-sn-app` | `172.16.10.0/28` | 11 | Application tier / VM workload | `t99-nsg-xerox-a-weu-01` | TO_BE_DEFINED |

**Reserved for Growth**: `172.16.10.16/28` - `172.16.10.240/28` (240 additional IPs available)

### 4.2 VNet Peering

**Peering Configuration** (TO_BE_IMPLEMENTED):

| Local VNet | Remote VNet | Allow Gateway Transit | Use Remote Gateway | Status |
|------------|-------------|----------------------|-------------------|--------|
| `t99-vnet-xerox-a-weu-01` | `t99-vnet-connectivity-a-weu-01` (Hub) | No | Yes | TO_BE_CONFIGURED |

**Peering Name**: `t99-peer-spoke-xerox-a-to-hub-a`

**Note**: VNet peering is not defined in the current Bicep template and must be configured separately to enable hub connectivity.

### 4.3 Network Security Groups (NSG)

**NSG Name**: `t99-nsg-xerox-a-weu-01`

#### Inbound Security Rules

| Priority | Name | Source | Source Port | Destination | Dest Port | Protocol | Action | Description |
|----------|------|--------|-------------|-------------|-----------|----------|--------|-------------|
| 100 | `Allow_RDP_from_Management` | 172.16.3.0/24 | * | * | 3389 | TCP | Allow | Allow RDP from management subnet |
| 110 | `Allow_WinRM_from_Management` | 172.16.3.0/24 | * | * | 5985, 5986 | TCP | Allow | Allow WinRM from management subnet |
| 4096 | `DenyAllInbound` | * | * | * | * | * | Deny | Deny all other inbound traffic |

**Security Observations**:
- ✅ RDP access is restricted to management subnet only (172.16.3.0/24)
- ✅ WinRM access (HTTP/5985 and HTTPS/5986) is restricted to management subnet
- ✅ Default deny rule at priority 4096
- ⚠️ No application-specific inbound rules defined (add as needed for workload)

#### Outbound Security Rules

| Priority | Name | Source | Source Port | Destination | Dest Port | Protocol | Action | Description |
|----------|------|--------|-------------|-------------|-----------|----------|--------|-------------|
| 100 | `Allow_HTTPS_Outbound` | * | * | Internet | 443 | TCP | Allow | Allow HTTPS outbound |
| 110 | `Allow_DNS_Outbound` | * | * | * | 53 | UDP | Allow | Allow DNS outbound |

**Security Observations**:
- ✅ HTTPS outbound allowed for internet connectivity
- ✅ DNS queries allowed (required for name resolution)
- ⚠️ No explicit deny-all outbound rule (Azure default allows VNet and Internet)
- ⚠️ Consider adding explicit outbound rules for tighter security

**NSG Association**:
- Associated with subnet: `t99-sn-app`

### 4.4 Route Tables

**Status**: TO_BE_DEFINED

A User-Defined Route (UDR) table should be created and associated with the `t99-sn-app` subnet to force traffic through the hub:

**Recommended Route Table Name**: `t99-rt-xerox-a-weu-01`

**Recommended Routes**:

| Route Name | Address Prefix | Next Hop Type | Next Hop IP | Purpose |
|-----------|----------------|---------------|-------------|---------|
| `to-internet` | `0.0.0.0/0` | Virtual Appliance | `172.16.0.68` (Hub Firewall) | Force internet traffic through hub |
| `to-onprem` | `172.25.0.0/16` | Virtual Network Gateway | - | On-premises connectivity |

**Note**: Route table is not defined in the current Bicep template and must be created separately.

---

## 5. Compute Resources

### 5.1 Virtual Machine Specifications

| Property | Value |
|----------|-------|
| **VM Name** | `t99vmxeroxaweu01` |
| **Computer Name** | `t99vmxeroxaweu01` (same as VM name) |
| **VM Size** | `Standard_D2s_v3` (2 vCPUs, 8 GB RAM) |
| **Operating System** | Windows Server 2022 Datacenter Azure Edition |
| **OS Publisher** | `MicrosoftWindowsServer` |
| **OS Offer** | `WindowsServer` |
| **OS SKU** | `2022-datacenter-azure-edition` |
| **OS Version** | `latest` |
| **Resource Group** | TO_BE_DEFINED |
| **Availability Set** | None |
| **Availability Zone** | None |
| **Managed Identity** | None |

**VM Naming**:
- VM name is 18 characters (`t99vmxeroxaweu01`) - within NetBIOOS 15-character limit considerations
- ⚠️ **Naming Convention Deviation**: VM name doesn't follow standard pattern `t99-vm-xerox-wa01` due to character constraints
- Recommended format for VMs: `{customerCode}-vm-{function}-{osType}{environment}{sequenceNumber}`
- Example: `t99-vm-app-wa01` (14 chars)

### 5.2 OS Disk Configuration

| Property | Value |
|----------|-------|
| **Disk Name** | `t99vmxeroxaweu01_osdisk_1` |
| **Disk Type** | `Premium_LRS` (Premium SSD) |
| **Create Option** | `FromImage` |
| **Caching** | `ReadWrite` |
| **Disk Encryption** | Not configured (uses Azure Storage encryption by default) |

### 5.3 Data Disk Configuration

**Default Configuration**: No data disk

**Conditional Data Disk** (if `dataDiskSizeGB > 0`):

| Property | Value |
|----------|-------|
| **Disk Name** | `t99vmxeroxaweu01_datadisk_0` |
| **LUN** | 0 |
| **Disk Size** | Parameterized (`dataDiskSizeGB`) |
| **Disk Type** | `Premium_LRS` (Premium SSD) |
| **Create Option** | `Empty` |
| **Caching** | `ReadWrite` |

**Current Parameter Value**: `dataDiskSizeGB = 0` (no data disk)

**Common Data Disk Sizes**:
- 128 GB - Small workloads
- 256 GB - Medium workloads
- 512 GB - Large workloads
- 1024 GB (1 TB) - Database/data-intensive workloads

### 5.4 VM Configuration

**Windows Configuration**:

| Setting | Value |
|---------|-------|
| **VM Agent** | Enabled (`provisionVMAgent: true`) |
| **Automatic Updates** | Enabled (`enableAutomaticUpdates: true`) |
| **Patch Mode** | `AutomaticByOS` (Windows Update manages patches) |
| **Assessment Mode** | `ImageDefault` |

**Boot Diagnostics**:
- **Enabled**: Yes
- **Storage Account**: Managed storage account (automatic)

### 5.5 Admin Credentials

**Admin Username**: `azureadmin` (parameterized)
**Admin Password**: Marked as `@secure()` parameter

⚠️ **SECURITY WARNING**: The parameter file contains placeholder password `CHANGE_ME_USE_KEY_VAULT`

**Recommended Approach**:
- Store credentials in **Azure Key Vault**
- Reference Key Vault secrets in Bicep parameters using:
  ```bicep
  param adminPassword = az.getSecret('subscriptionId', 'resourceGroup', 'keyVaultName', 'secretName')
  ```

### 5.6 Network Interface

| Property | Value |
|----------|-------|
| **NIC Name** | `t99-nic-xerox-a-weu-01` |
| **IP Configuration Name** | `ipconfig1` |
| **Private IP Allocation** | `Dynamic` (DHCP assigned from subnet range) |
| **Public IP Address** | None |
| **Associated Subnet** | `t99-sn-app` (172.16.10.0/28) |
| **Primary NIC** | Yes |

**Expected Private IP Range**: `172.16.10.4` - `172.16.10.14` (first usable: .4, Azure reserves .0-.3)

---

## 6. PaaS Services

**Status**: None defined in current Bicep template

**Recommendations for Future**:
- **Azure Key Vault**: Store VM credentials, certificates, secrets
- **Azure Storage Account**: Boot diagnostics, logs, backups
- **Log Analytics Workspace**: Centralized logging and monitoring
- **Recovery Services Vault**: VM backup

---

## 7. Security

### 7.1 Network Security

**Implemented**:
- ✅ Network Security Group with explicit allow rules
- ✅ RDP/WinRM access restricted to management subnet only
- ✅ Default deny-all inbound rule

**To Be Implemented**:
- ⚠️ User-Defined Routes (UDR) to force traffic through hub firewall
- ⚠️ VNet peering to hub for centralized network security
- ⚠️ Azure Firewall rules (if using Azure Firewall in hub)

### 7.2 Identity & Access Management

**VM Access**:
- Local administrator account: `azureadmin`
- ⚠️ No Azure AD / Entra ID integration configured
- ⚠️ No Managed Identity assigned

**Recommendations**:
- Enable **Azure AD authentication** for Windows VMs
- Assign **System-assigned Managed Identity** for Azure service access
- Use **Azure Key Vault** for credential management
- Implement **Just-in-Time (JIT) VM access** via Defender for Cloud

### 7.3 Disk Encryption

**Current State**:
- OS and data disks use Azure Storage Service Encryption (SSE) by default
- ⚠️ **Azure Disk Encryption (ADE)** not configured
- ⚠️ **Encryption at Host** not enabled

**Recommendations**:
- Enable **Azure Disk Encryption** using BitLocker (Windows)
- Use **Disk Encryption Set** with customer-managed keys (CMK) for enhanced control
- Enable **Encryption at Host** for temp disk and cache encryption

### 7.4 Microsoft Defender for Cloud

**Status**: TO_BE_CONFIGURED

**Recommended Configuration**:

| Defender Plan | Recommendation | Configuration |
|---------------|----------------|---------------|
| **Defender for Servers** | Plan 2 | Enable vulnerability assessment, JIT access |
| **Defender for Storage** | Standard | If storage account is created |
| **Defender for Key Vault** | Standard | If Key Vault is created |

**Email Notifications**: TO_BE_DEFINED

### 7.5 Vulnerability Management

**Status**: TO_BE_CONFIGURED

**Recommendations**:
- Deploy **Microsoft Defender vulnerability assessment** (integrated with Defender for Servers)
- Enable **Update Management** via Azure Automation or Azure Update Manager
- Schedule regular vulnerability scans

---

## 8. Monitoring and Diagnostics

### 8.1 Boot Diagnostics

**Status**: Enabled

| Property | Value |
|----------|-------|
| **Enabled** | Yes |
| **Storage Type** | Managed storage account (automatic) |

Boot diagnostics captures:
- Serial console output
- Screenshots of VM
- Useful for troubleshooting boot failures

### 8.2 Azure Monitor Integration

**Status**: TO_BE_CONFIGURED

**Recommended Resources**:

| Resource | Recommendation |
|----------|----------------|
| **Log Analytics Workspace** | `t99-log-management-a-weu-01` (centralized) |
| **Azure Monitor Agent** | Deploy to VM for log collection |
| **Diagnostic Settings** | Enable for VNet, NSG, VM |

**Recommended Logs to Collect**:
- Windows Event Logs (System, Application, Security)
- Performance counters (CPU, Memory, Disk)
- IIS logs (if web server role is installed)
- NSG Flow Logs

### 8.3 Alerts

**Status**: TO_BE_CONFIGURED

**Recommended Alerts**:
- VM CPU > 90% for 15 minutes
- VM Memory > 90% for 15 minutes
- VM disk space < 10% free
- VM stopped/deallocated
- NSG rule triggered (security)

---

## 9. Backup and Recovery

**Status**: NOT CONFIGURED

### 9.1 Azure Backup

**Recommendation**: Configure Azure Backup for VM

**Recovery Services Vault**:

| Property | Value |
|----------|-------|
| **Name** | `t99-rsv-management-a-weu-01` |
| **Resource Group** | `t99-rg-management-a-backup-weu` |
| **Region** | West Europe |
| **Storage Replication** | LRS (for acceptance) or GRS (for production) |

**Backup Policy**:

| Property | Recommended Value |
|----------|-------------------|
| **Policy Name** | `t99-vm-backup-policy-acceptance` |
| **Backup Frequency** | Daily |
| **Backup Time** | 02:00 UTC+1 |
| **Retention** | 7 daily, 4 weekly |
| **Instant Restore Snapshots** | 2 days |

### 9.2 Disaster Recovery

**Status**: TO_BE_DEFINED

For production environments, consider:
- **Azure Site Recovery (ASR)** for VM replication
- **Cross-region replication** (e.g., West Europe → North Europe)
- **RTO/RPO targets** based on business requirements

---

## 10. Azure Policies

### 10.1 Subscription-Level Policies

**Status**: TO_BE_DEFINED

**Recommended Policy Assignments**:

| Policy / Initiative | Effect | Purpose |
|---------------------|--------|---------|
| `Require tags on resources` | Audit/Deny | Enforce mandatory tags |
| `Allowed VM SKUs` | Deny | Restrict VM sizes (cost control) |
| `Require disk encryption` | Audit/Deny | Ensure all disks are encrypted |
| `Require NSG on subnets` | Audit/Deny | Ensure network security |
| `Block public IP addresses` | Deny | Prevent public IP assignment (if required) |

**Note**: Management group-level policies may already apply from parent scopes.

---

## 11. Cost Management

### 11.1 Current Estimated Costs

**VM Cost Estimate** (West Europe, Standard_D2s_v3):
- **VM (Windows)**: ~€90-110/month (Pay-As-You-Go)
- **OS Disk (Premium SSD 128GB)**: ~€20/month
- **Data Disk (if 256GB Premium SSD)**: ~€50/month
- **VNet**: No charge
- **NSG**: No charge
- **NIC**: No charge

**Monthly Total (without data disk)**: ~€110-130/month
**Monthly Total (with 256GB data disk)**: ~€160-180/month

**Cost Optimization**:
- Consider **Reserved Instances** (1 or 3 years) for 40-60% savings if long-term
- Use **Azure Hybrid Benefit** if Windows Server licenses available (saves ~40%)
- Auto-shutdown VM during non-business hours if acceptance environment

### 11.2 Budget Configuration

**Recommendation**:

| Budget Name | Amount | Alert Threshold | Alert Recipients |
|-------------|--------|-----------------|------------------|
| `t99-budget-xerox-monthly-acceptance` | €200/month | 80%, 100% | TO_BE_DEFINED |

**Cost Anomaly Detection**: Enable for unexpected spending spikes

---

## 12. Access Control (RBAC)

**Status**: TO_BE_DEFINED

### 12.1 Subscription-Level RBAC

**Recommended Role Assignments**:

| Role | Scope | Assigned To (Group/User) | Justification |
|------|-------|-------------------------|---------------|
| **Contributor** | Subscription | `t99-grp-workload-engineers` | Full resource management |
| **Reader** | Subscription | `t99-grp-auditors` | Read-only audit access |
| **Virtual Machine Contributor** | Resource Group | `t99-grp-app-team` | VM-only management |

### 12.2 Privileged Identity Management (PIM)

**Recommendation**: Enable PIM for production environments

| Role | Activation Duration | Approval Required |
|------|-------------------|-------------------|
| **Contributor** | 8 hours | Yes |
| **Owner** | 4 hours | Yes |

---

## 13. Deployment Specifications

### 13.1 Deployment Prerequisites

Before deploying the Bicep template:

- [ ] **Azure Subscription** created and accessible
- [ ] **Resource Group** created (e.g., `t99-rg-xerox-a-network-weu`)
- [ ] **Contributor** or **Owner** role on resource group
- [ ] **Azure CLI** or **Azure PowerShell** installed
- [ ] **Bicep CLI** installed (minimum version 0.4.0)
- [ ] **Azure Key Vault** created with admin credentials stored
- [ ] **VNet peering** to hub planned (manual post-deployment step)
- [ ] **Route table** created and ready to associate

### 13.2 Parameter Configuration

**Required Parameters to Update**:

| Parameter | Current Value | Action Required |
|-----------|--------------|-----------------|
| `adminUsername` | `azureadmin` | ✅ OK or change as needed |
| `adminPassword` | `CHANGE_ME_USE_KEY_VAULT` | ⚠️ **MUST CHANGE** - Use Key Vault reference |
| `vnetAddressSpace` | `172.16.10.0/24` | ✅ OK (follows IP scheme) |
| `subnetAddressPrefix` | `172.16.10.0/28` | ✅ OK |
| `vmSize` | `Standard_D2s_v3` | ✅ OK or adjust based on workload |
| `dataDiskSizeGB` | `0` | Set to 128/256/512 if data disk needed |
| `tags.CostCenter` | `TO_BE_DEFINED` | ⚠️ **MUST DEFINE** |
| `tags.Owner` | `TO_BE_DEFINED` | ⚠️ **MUST DEFINE** |
| `tags.Criticality` | `TO_BE_DEFINED` | ⚠️ **MUST DEFINE** |

**Parameter File Location**: `xerox.bicepparam`

### 13.3 Deployment Commands

**Using Azure CLI**:

```bash
# Login to Azure
az login

# Set subscription
az account set --subscription "t99-sub-xerox-a"

# Create resource group (if not exists)
az group create --name t99-rg-xerox-a-network-weu --location westeurope

# Deploy Bicep template with parameter file
az deployment group create \
  --resource-group t99-rg-xerox-a-network-weu \
  --template-file xerox.bicep \
  --parameters xerox.bicepparam
```

**Using Azure PowerShell**:

```powershell
# Login to Azure
Connect-AzAccount

# Set subscription
Set-AzContext -Subscription "t99-sub-xerox-a"

# Create resource group (if not exists)
New-AzResourceGroup -Name t99-rg-xerox-a-network-weu -Location westeurope

# Deploy Bicep template with parameter file
New-AzResourceGroupDeployment `
  -ResourceGroupName t99-rg-xerox-a-network-weu `
  -TemplateFile xerox.bicep `
  -TemplateParameterFile xerox.bicepparam
```

### 13.4 Deployment Order

**Automated via Bicep**:
1. Network Security Group (`t99-nsg-xerox-a-weu-01`)
2. Virtual Network (`t99-vnet-xerox-a-weu-01`) with subnet
3. Network Interface (`t99-nic-xerox-a-weu-01`)
4. Virtual Machine (`t99vmxeroxaweu01`) with OS disk
5. Data disk (if `dataDiskSizeGB > 0`)

**Manual Post-Deployment Steps**:
6. Create route table and associate with subnet
7. Configure VNet peering to hub VNet
8. Verify DNS resolution to identity servers
9. Configure Azure Backup for VM
10. Enable Azure Monitor Agent
11. Configure diagnostic settings
12. Test RDP connectivity from management subnet
13. Join VM to domain (if required)
14. Install required applications/roles
15. Configure VM firewall rules (if needed)

### 13.5 Deployment Validation

**Automated Output Values**:

The Bicep template outputs the following values for validation:

| Output | Purpose |
|--------|---------|
| `vnetId` | Resource ID of VNet |
| `vnetName` | Name of VNet |
| `subnetId` | Resource ID of subnet |
| `vmId` | Resource ID of VM |
| `vmName` | Name of VM |
| `privateIPAddress` | Private IP assigned to VM |
| `nsgId` | Resource ID of NSG |
| `nicId` | Resource ID of NIC |

**Validation Commands**:

```bash
# Get deployment outputs
az deployment group show \
  --resource-group t99-rg-xerox-a-network-weu \
  --name <deployment-name> \
  --query properties.outputs

# Verify VNet
az network vnet show --resource-group t99-rg-xerox-a-network-weu --name t99-vnet-xerox-a-weu-01

# Verify VM status
az vm show --resource-group t99-rg-xerox-a-network-weu --name t99vmxeroxaweu01 --show-details

# Get VM private IP
az vm show --resource-group t99-rg-xerox-a-network-weu --name t99vmxeroxaweu01 \
  --show-details --query privateIps -o tsv
```

---

## 14. Validation and Testing

### 14.1 Post-Deployment Validation Checklist

**Infrastructure Validation**:

- [ ] Resource group created and contains all resources
- [ ] VNet deployed with correct address space (172.16.10.0/24)
- [ ] Subnet deployed with correct address prefix (172.16.10.0/28)
- [ ] NSG created and associated with subnet
- [ ] NSG rules configured as specified
- [ ] VM deployed with correct size (Standard_D2s_v3)
- [ ] VM running (PowerState: Running)
- [ ] Private IP address assigned from subnet range
- [ ] DNS servers configured (172.16.2.4, 172.16.2.5)
- [ ] Boot diagnostics enabled
- [ ] All resources tagged with mandatory tags

**Network Validation**:

- [ ] VNet peering to hub configured and status = Connected
- [ ] Route table created and associated with subnet
- [ ] DNS resolution to Azure services working
- [ ] DNS resolution to on-premises resources working (if applicable)
- [ ] Outbound HTTPS connectivity to internet working (curl/wget test)

**Security Validation**:

- [ ] RDP access from management subnet successful
- [ ] RDP access from internet blocked (expected)
- [ ] WinRM access from management subnet successful
- [ ] NSG flow logs enabled (optional)
- [ ] VM agent installed and communicating

**Backup & Monitoring** (if configured):

- [ ] Azure Backup policy assigned
- [ ] First backup successful
- [ ] Azure Monitor Agent deployed
- [ ] Logs flowing to Log Analytics workspace
- [ ] Alerts configured and tested

### 14.2 Test Scenarios

**Test 1: RDP Connectivity from Management Subnet**

**Prerequisites**: Jumpbox or management VM in subnet 172.16.3.0/24

**Steps**:
1. From management VM, open Remote Desktop Connection
2. Connect to VM private IP address (e.g., 172.16.10.4)
3. Authenticate with `azureadmin` credentials
4. Verify successful login

**Expected Result**: ✅ RDP connection successful

---

**Test 2: DNS Resolution**

**Steps**:
1. RDP into VM
2. Open PowerShell
3. Run: `nslookup microsoft.com`
4. Run: `nslookup azure.microsoft.com`
5. Verify DNS servers respond (172.16.2.4, 172.16.2.5)

**Expected Result**: ✅ DNS queries resolve successfully

---

**Test 3: Outbound Internet Connectivity**

**Steps**:
1. RDP into VM
2. Open PowerShell
3. Run: `Test-NetConnection -ComputerName microsoft.com -Port 443`
4. Run: `Invoke-WebRequest -Uri https://www.microsoft.com`

**Expected Result**: ✅ HTTPS connection successful (port 443 open)

---

**Test 4: NSG Rule Enforcement - RDP from Internet Blocked**

**Prerequisites**: Attempt RDP from non-management subnet or internet

**Steps**:
1. From unauthorized network, attempt RDP to VM private IP
2. Connection should timeout

**Expected Result**: ✅ Connection denied by NSG

---

**Test 5: Windows Update Functionality**

**Steps**:
1. RDP into VM
2. Open Windows Update settings
3. Click "Check for updates"
4. Verify updates download and install

**Expected Result**: ✅ Automatic updates working

---

**Test 6: VNet Peering Connectivity**

**Prerequisites**: VNet peering to hub configured

**Steps**:
1. From VM, ping a resource in hub VNet (e.g., hub firewall IP 172.16.0.68)
2. Test connectivity to resources in other spoke VNets (routed via hub)

**Expected Result**: ✅ Hub and spoke-to-spoke connectivity working

---

## 15. Operations and Maintenance

### 15.1 Operational Procedures

**VM Patching**:
- **Method**: Automatic updates enabled (AutomaticByOS)
- **Schedule**: Windows Update manages schedule
- **Maintenance Window**: TO_BE_DEFINED (recommend Sunday 02:00-06:00)
- **Procedure**: Automatic via Windows Update
- **For manual updates**: Use Azure Update Management or Azure Update Manager

**Backup Restoration**:
- **Location**: Recovery Services Vault (when configured)
- **Procedure**: [Azure Backup Restore Documentation](https://learn.microsoft.com/en-us/azure/backup/backup-azure-arm-restore-vms)

**VM Resizing**:
- **Current Size**: Standard_D2s_v3 (2 vCPUs, 8 GB RAM)
- **Procedure**: Stop VM → Change size → Start VM
- **Allowed Sizes**: Check Azure VM size families for West Europe region

**Adding Subnets**:
- **Procedure**: Update Bicep template and redeploy (or add manually via portal)
- **Available Range**: 172.16.10.16/28 - 172.16.10.240/28

**Incident Response**:
- **Playbook**: TO_BE_DEFINED
- **Escalation**: TO_BE_DEFINED
- **Contact**: TO_BE_DEFINED

### 15.2 Maintenance Windows

| Resource Type | Maintenance Window | Frequency | Owner | Notification |
|---------------|-------------------|-----------|-------|--------------|
| **VM (OS patches)** | Sunday 02:00-06:00 UTC+1 | Weekly (automatic) | Platform Team | TO_BE_DEFINED |
| **Azure services** | Azure-managed | As needed | Microsoft | Azure Service Health |
| **Application updates** | TO_BE_DEFINED | As needed | Application Team | TO_BE_DEFINED |

### 15.3 Troubleshooting

**VM Won't Start**:
1. Check boot diagnostics in Azure Portal
2. Review serial console output
3. Check NSG rules for conflicts
4. Verify disk health and quotas

**Cannot RDP to VM**:
1. Verify VM is running (PowerState = Running)
2. Check source IP is in management subnet (172.16.3.0/24)
3. Verify NSG rule priority and configuration
4. Test VM connectivity using Azure Bastion (if available)
5. Check Windows Firewall rules on VM

**DNS Resolution Issues**:
1. Verify DNS servers configured (172.16.2.4, 172.16.2.5)
2. Check VNet peering status to identity VNet
3. Verify DNS servers in identity VNet are online
4. Test with `nslookup` and `Resolve-DnsName`

**No Internet Connectivity**:
1. Verify route table configured and associated with subnet
2. Check hub firewall rules allow outbound traffic
3. Verify VNet peering to hub is connected
4. Check NSG outbound rules (should allow 443, 53)

---

## 16. Appendix

### Appendix A: IP Address Allocation

| Subscription | VNet | Subnet | IP Range | Usable IPs | Purpose |
|--------------|------|--------|----------|------------|---------|
| t99-sub-xerox-a | t99-vnet-xerox-a-weu-01 | t99-sn-app | 172.16.10.0/28 | 11 (172.16.10.4 - .14) | Application tier / VM workload |
| t99-sub-xerox-a | t99-vnet-xerox-a-weu-01 | RESERVED | 172.16.10.16/28 - 172.16.10.240/28 | 225+ | Future growth |

**Azure Reserved IPs (per subnet)**:
- `.0` - Network address
- `.1` - Azure default gateway
- `.2` - Azure DNS mapping
- `.3` - Azure reserved (future use)
- `.255` - Broadcast address (not used in Azure)

**Actual Usable Range for t99-sn-app**: `172.16.10.4` - `172.16.10.14`

---

### Appendix B: References

**Standards and Documentation**:
- [Naming Convention Standard](../../../docs/standards/naming-convention.md)
- [IP Addressing Scheme](../../../docs/standards/ip-addressing-scheme.md)
- [LLD Template Standard](../../../docs/standards/lld-template-standard.md)

**Azure Documentation**:
- [Azure Virtual Machines](https://learn.microsoft.com/en-us/azure/virtual-machines/)
- [Azure Virtual Network](https://learn.microsoft.com/en-us/azure/virtual-network/)
- [Network Security Groups](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview)
- [Azure Backup for VMs](https://learn.microsoft.com/en-us/azure/backup/backup-azure-vms-introduction)
- [Azure Monitor for VMs](https://learn.microsoft.com/en-us/azure/azure-monitor/vm/vminsights-overview)
- [Azure Well-Architected Framework](https://learn.microsoft.com/en-us/azure/well-architected/)

**Bicep Resources**:
- [Bicep Documentation](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
- [Bicep File Structure](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/file)

---

### Appendix C: Change Log

| Date | Version | Section | Change | Author | Approved By |
|------|---------|---------|--------|--------|-------------|
| 2026-01-09 | 1.0 | All | Initial LLD document generated from Bicep code analysis | Azure Infrastructure Agent | TO_BE_APPROVED |

---

### Appendix D: Code Repository

**Infrastructure-as-Code Location**:
- **Repository**: `azure-Infrastructure-agent`
- **Path**: `azure-workloads\Customer\t99\bicep\`
- **Files**:
  - `xerox.bicep` - Main Bicep template
  - `xerox.bicepparam` - Parameter file

**Version Control**: TO_BE_DEFINED (Git repository, branch strategy)

---

### Appendix E: Known Issues and Limitations

**Current Limitations**:

1. **VNet Peering Not Configured**: Must be configured manually after deployment
2. **Route Table Not Defined**: Must be created and associated separately
3. **No Backup Configuration**: Azure Backup must be configured manually
4. **No Monitoring**: Azure Monitor Agent and Log Analytics must be configured separately
5. **VM Name Non-Standard**: VM name `t99vmxeroxaweu01` doesn't follow standard pattern with hyphens
6. **No Managed Identity**: VM does not have managed identity assigned
7. **No Disk Encryption**: Azure Disk Encryption (ADE) not enabled
8. **Placeholder Credentials**: Parameter file contains non-production password

**Recommended Fixes**:
- Update Bicep template to include VNet peering as a separate module
- Create route table Bicep module
- Add backup configuration module
- Add monitoring configuration module
- Consider renaming VM to follow standard (breaking change)
- Add managed identity assignment in Bicep
- Add Azure Disk Encryption configuration
- Use Key Vault references for all secrets

---

### Appendix F: Compliance and Governance

**Regulatory Compliance**: TO_BE_DEFINED

**Relevant Compliance Frameworks** (if applicable):
- [ ] GDPR (EU data protection)
- [ ] ISO 27001
- [ ] SOC 2
- [ ] HIPAA
- [ ] PCI-DSS

**Data Classification**: TO_BE_DEFINED

**Data Residency**: West Europe (Netherlands)

**Audit Logging**: TO_BE_CONFIGURED
- Enable Azure Activity Log
- Enable NSG Flow Logs
- Enable VM audit logs via Azure Monitor

---

## Document Approval

| Role | Name | Signature | Date |
|------|------|-----------|------|
| **Author** | Azure Infrastructure Agent | - | 2026-01-09 |
| **Technical Reviewer** | TO_BE_DEFINED | - | - |
| **Security Reviewer** | TO_BE_DEFINED | - | - |
| **Architect Approval** | TO_BE_DEFINED | - | - |
| **Client Approval** | TO_BE_DEFINED | - | - |

---

**END OF DOCUMENT**
