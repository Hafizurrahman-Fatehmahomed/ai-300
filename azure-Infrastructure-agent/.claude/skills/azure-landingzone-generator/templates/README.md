# Azure Landing Zone Generator - Templates

This directory contains template files used by the Azure Landing Zone Generator skill to create parameter files for both Bicep and Terraform deployments.

## Template Files

### Bicep Templates

#### `connectivity.bicepparam.template`
**Purpose:** Template for connectivity hub (hub subscription) parameter files.

**Variables:**
- `{{customerCode}}` - Customer identifier
- `{{environment}}` - Environment code (d, t, a, p)
- `{{region}}` - Region code (weu, neu, etc.)
- `{{azureRegion}}` - Azure region name (westeurope, northeurope, etc.)
- `{{hubAddressSpace}}` - Hub VNet CIDR (e.g., 10.0.0.0/16)
- `{{gatewaySubnetPrefix}}` - Gateway subnet CIDR
- `{{firewallSubnetName}}` - Firewall subnet name (AzureFirewallSubnet or custom for NVA)
- `{{firewallSubnetPrefix}}` - Firewall subnet CIDR
- `{{managementSubnetPrefix}}` - Management subnet CIDR
- `{{deployVpnGateway}}` - true/false
- `{{deployExpressRouteGateway}}` - true/false
- `{{deployAzureFirewall}}` - true/false
- `{{managementIpRange}}` - Allowed management IP range
- `{{environmentName}}` - Full environment name (Development, Test, etc.)
- `{{costCenter}}` - Cost center code
- `{{owner}}` - Owner email
- `{{complianceFramework}}` - Compliance framework (ISO27001, etc.)
- `{{timestamp}}` - Generation timestamp

**Used for:** Hub subscription with VPN/ER Gateway and Azure Firewall or NVA

---

#### `spoke.bicepparam.template`
**Purpose:** Template for spoke subscription parameter files.

**Variables:**
- `{{customerCode}}` - Customer identifier
- `{{environment}}` - Environment code
- `{{region}}` - Region code
- `{{azureRegion}}` - Azure region name
- `{{subscriptionType}}` - identity, management, security, or infra-azure
- `{{subscriptionTypeName}}` - Human-readable name
- `{{spokeAddressSpace}}` - Spoke VNet CIDR
- `{{subnets}}` - Array of subnet objects
  - `{{function}}` - Subnet name
  - `{{addressPrefix}}` - Subnet CIDR
  - `{{serviceEndpoints}}` - Optional service endpoints
  - `{{privateEndpointNetworkPolicies}}` - Optional policy setting
- `{{dnsServer1}}`, `{{dnsServer2}}` - DNS server IPs
- `{{hubResourceGroupName}}` - Hub resource group name
- `{{hubVnetName}}` - Hub VNet name
- `{{hubSubscriptionId}}` - Hub subscription ID
- `{{hubAddressSpace}}` - Hub VNet CIDR
- `{{hubFirewallIp}}` - Hub firewall internal IP (next-hop)
- `{{managementIpRange}}` - Management IP range
- `{{managementSpokeAddressSpace}}` - Management spoke CIDR
- `{{environmentName}}` - Environment name
- `{{costCenter}}` - Cost center
- `{{owner}}` - Owner email
- `{{criticality}}` - Criticality level
- `{{complianceFramework}}` - Compliance framework
- `{{timestamp}}` - Generation timestamp

**Used for:** Identity, management, security, and infra-azure spokes

---

### Terraform Templates

#### `terraform.tfvars.template`
**Purpose:** Unified template for both hub and spoke Terraform variable files.

**Variables:**
- All variables from Bicep templates above
- `{{isHub}}` - Boolean flag for hub-specific sections
- `{{isSpoke}}` - Boolean flag for spoke-specific sections
- `{{vpnGatewayEnabled}}` - true/false
- `{{expressRouteGatewayEnabled}}` - true/false
- `{{azureFirewallEnabled}}` - true/false
- `{{fortigateEnabled}}` - true/false
- `{{backupPolicy}}` - Backup policy name

**Conditional Sections:**
- `{{#isHub}}...{{/isHub}}` - Only rendered for hub
- `{{#isSpoke}}...{{/isSpoke}}` - Only rendered for spoke

**Used for:** Both hub and spoke Terraform deployments

---

## Template Syntax

Templates use Mustache-style syntax:

### Variable Interpolation
```
{{variableName}}
```

### Conditional Sections
```
{{#condition}}
  Content shown if condition is true
{{/condition}}
```

### Iteration
```
{{#array}}
  {{property}}
{{/array}}
```

### Inverted Sections
```
{{^condition}}
  Content shown if condition is false
{{/condition}}
```

---

## Usage in Skill

When the skill generates parameter files, it:

1. **Reads the appropriate template** based on:
   - IaC tool (Bicep or Terraform)
   - Subscription type (hub, identity, management, security, infra-azure)

2. **Populates variables** from:
   - User-provided parameters (customer code, environment, etc.)
   - Calculated values (resource names, IP addresses)
   - Project standards (naming conventions, IP schemes)

3. **Renders the template** using a template engine

4. **Writes the output** to the customer's folder

---

## Customization

To customize templates:

1. **Edit the template file** directly
2. **Add new variables** by inserting `{{variableName}}`
3. **Modify conditional logic** using `{{#condition}}` blocks
4. **Test the changes** by regenerating a landing zone

**Example: Adding a custom tag**

In `spoke.bicepparam.template`, add:
```bicep
param tags = {
  Environment: '{{environmentName}}'
  CostCenter: '{{costCenter}}'
  Owner: '{{owner}}'
  ManagedBy: 'Bicep'
  Workload: '{{subscriptionType}}'
  Criticality: '{{criticality}}'
  Compliance: '{{complianceFramework}}'
  CustomTag: '{{customTagValue}}'  // <-- New tag
}
```

Then ensure the skill provides `{{customTagValue}}` when rendering.

---

## Template Best Practices

1. **Use descriptive variable names** that clearly indicate purpose
2. **Include comments** explaining complex sections
3. **Provide examples** for array/object structures
4. **Set sensible defaults** where possible
5. **Document all variables** in this README
6. **Test templates** with various input combinations
7. **Version control** template changes

---

## Variable Reference

### Common Variables (All Templates)

| Variable | Description | Example |
|----------|-------------|---------|
| `{{customerCode}}` | Customer identifier | `abc123`, `cc` |
| `{{environment}}` | Environment code | `d`, `t`, `a`, `p` |
| `{{environmentName}}` | Environment name | `Development`, `Production` |
| `{{region}}` | Region code | `weu`, `neu` |
| `{{azureRegion}}` | Azure region name | `westeurope`, `northeurope` |
| `{{timestamp}}` | Generation time | `2025-01-06T12:00:00Z` |
| `{{costCenter}}` | Cost center code | `IT-OPS-001` |
| `{{owner}}` | Owner email | `platform-team@company.com` |
| `{{complianceFramework}}` | Compliance | `ISO27001`, `SOC2` |
| `{{criticality}}` | Criticality level | `Low`, `Medium`, `High`, `Critical` |

### Networking Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `{{hubAddressSpace}}` | Hub VNet CIDR | `10.0.0.0/16` |
| `{{spokeAddressSpace}}` | Spoke VNet CIDR | `10.1.0.0/16` |
| `{{gatewaySubnetPrefix}}` | Gateway subnet | `10.0.0.0/26` |
| `{{firewallSubnetPrefix}}` | Firewall subnet | `10.0.1.0/26` |
| `{{managementSubnetPrefix}}` | Management subnet | `10.0.2.0/24` |
| `{{hubFirewallIp}}` | Firewall internal IP | `10.0.1.4` or `10.0.2.4` |
| `{{dnsServer1}}` | Primary DNS | `10.1.0.4` |
| `{{dnsServer2}}` | Secondary DNS | `10.1.0.5` |
| `{{managementIpRange}}` | Management IPs | `89.221.186.80/28` |

### Hub-Specific Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `{{deployVpnGateway}}` | Deploy VPN Gateway | `true`, `false` |
| `{{deployExpressRouteGateway}}` | Deploy ER Gateway | `true`, `false` |
| `{{deployAzureFirewall}}` | Deploy Azure Firewall | `true`, `false` |
| `{{vpnGatewayEnabled}}` | VPN enabled (TF) | `true`, `false` |
| `{{expressRouteGatewayEnabled}}` | ER enabled (TF) | `true`, `false` |
| `{{azureFirewallEnabled}}` | Firewall enabled (TF) | `true`, `false` |
| `{{fortigateEnabled}}` | FortiGate enabled (TF) | `true`, `false` |
| `{{firewallSubnetName}}` | Firewall subnet name | `AzureFirewallSubnet`, `FortiGate-Internal` |

### Spoke-Specific Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `{{subscriptionType}}` | Spoke type | `identity`, `management`, `security`, `infra-azure` |
| `{{subscriptionTypeName}}` | Human-readable type | `Identity`, `Management` |
| `{{hubResourceGroupName}}` | Hub RG | `abc123-rg-connectivity-p-network-weu` |
| `{{hubVnetName}}` | Hub VNet name | `abc123-vnet-connectivity-p-weu-01` |
| `{{hubSubscriptionId}}` | Hub subscription ID | `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` |
| `{{managementSpokeAddressSpace}}` | Management spoke CIDR | `10.2.0.0/16` |

### Array Variables

| Variable | Description | Structure |
|----------|-------------|-----------|
| `{{subnets}}` | Subnet definitions | `[{function, addressPrefix, serviceEndpoints, privateEndpointNetworkPolicies}]` |
| `{{dnsServers}}` | DNS server list | `["10.1.0.4", "10.1.0.5"]` |

---

## Adding New Templates

To add a new template:

1. **Create the template file** in this directory
   ```
   templates/new-template-name.template
   ```

2. **Define variables** using `{{variableName}}` syntax

3. **Document the template** in this README:
   - Purpose
   - Variables
   - Usage

4. **Update the skill** to use the new template:
   - Add logic to select the template
   - Provide variable values
   - Render and write output

5. **Test thoroughly** with different scenarios

---

## Troubleshooting

### Common Issues

**Variable not rendering:**
- Check spelling: `{{variableName}}` must match exactly
- Ensure variable is provided by skill
- Verify template syntax (closing braces)

**Conditional section not showing:**
- Check condition value (must be truthy)
- Verify `{{#condition}}...{{/condition}}` syntax
- Use `{{^condition}}` for inverted logic

**Array iteration not working:**
- Ensure array is not empty
- Check property names: `{{property}}` must exist
- Verify `{{#array}}...{{/array}}` syntax

**Generated file has syntax errors:**
- Check for missing commas in arrays/objects
- Verify proper escaping of special characters
- Test with Bicep/Terraform validators

---

## Version History

- **v1.0** - Initial templates for hub and spoke
  - Bicep connectivity template
  - Bicep spoke template
  - Terraform unified template

---

For more information, see [SKILL.md](../SKILL.md) and [REFERENCE.md](../REFERENCE.md).
