# HLD Generator - Examples

This document provides detailed examples of using the hld-generator skill in various scenarios.

---

## Example 1: Generate a Blank HLD Template

### Scenario
You're starting a new Azure Landing Zone project and need a structured HLD template to fill out manually.

### User Request
```
/hld-generator --template
```
or simply:
```
/hld-generator
```

### Skill Actions

1. **Read standard documents**:
   - `docs/standards/hld-template-standard.md`
   - `docs/standards/naming-convention.md`
   - `docs/standards/ip-addressing-scheme.md`

2. **Create output directory**:
   ```bash
   mkdir -p Architecture/Templates/HLD
   ```

3. **Copy template**:
   - Source: `.claude/skills/hld-generator/templates/hld-template.md`
   - Destination: `Architecture/Templates/HLD/hld-template.md`

4. **Confirm completion**:
   ```
   ✓ HLD template created successfully!

   Location: Architecture/Templates/HLD/hld-template.md

   Next Steps:
   - Review the template structure
   - Fill in all [TO BE COMPLETED] sections
   - Create architecture diagrams for sections 2.2, 3.1, and 4.1
   - Reference the standards documents as needed

   Related Standards:
   - Naming Convention: docs/standards/naming-convention.md
   - IP Addressing: docs/standards/ip-addressing-scheme.md
   - HLD Standard: docs/standards/hld-template-standard.md
   ```

### Output Structure
```
Architecture/
└── Templates/
    └── HLD/
        └── hld-template.md  (Complete template with all sections)
```

---

## Example 2: Generate Customer HLD from Bicep Code

### Scenario
You have an existing Azure Landing Zone implemented in Bicep for a customer called "Contoso" and need to generate HLD documentation from the code.

### Repository Structure
```
infrastructure/
├── bicep/
│   ├── management-groups.bicep
│   ├── subscriptions/
│   │   ├── connectivity.bicep
│   │   ├── identity.bicep
│   │   └── management.bicep
│   ├── networking/
│   │   ├── hub.bicep
│   │   ├── spoke.bicep
│   │   └── vnet-peering.bicep
│   ├── policies/
│   │   ├── naming-policy.bicep
│   │   ├── region-policy.bicep
│   │   └── security-policy.bicep
│   └── monitoring/
│       └── log-analytics.bicep
```

### User Request
```
/hld-generator --customer contoso --project azure-landing-zone
```

### Skill Actions

1. **Parse arguments**:
   - Customer: `contoso`
   - Project: `azure-landing-zone`
   - Mode: Customer (auto-detected)

2. **Read standards**:
   - `docs/standards/hld-template-standard.md`
   - `docs/standards/naming-convention.md`
   - `docs/standards/ip-addressing-scheme.md`

3. **Discover infrastructure files**:
   ```bash
   # Find all Bicep files
   Glob: **/*.bicep

   # Results:
   - infrastructure/bicep/management-groups.bicep
   - infrastructure/bicep/subscriptions/connectivity.bicep
   - infrastructure/bicep/subscriptions/identity.bicep
   - infrastructure/bicep/networking/hub.bicep
   - infrastructure/bicep/networking/spoke.bicep
   - infrastructure/bicep/policies/*.bicep
   ```

4. **Analyze code and extract details**:

   **From management-groups.bicep**:
   ```bicep
   // Extracted: Management group hierarchy
   - Root: Contoso
   - Platform (Identity, Connectivity, Management)
   - Landing Zones
   ```

   **From networking/hub.bicep**:
   ```bicep
   // Extracted: Hub VNet configuration
   - Address space: 10.0.0.0/16
   - Subnets: AzureFirewallSubnet, GatewaySubnet, AzureBastionSubnet
   - Location: westeurope
   ```

   **From networking/spoke.bicep**:
   ```bicep
   // Extracted: Spoke VNet pattern
   - Production spokes: 10.10.x.0/16
   - Non-production spokes: 172.16.x.0/16
   - Peering to hub enabled
   ```

   **From policies/**:
   ```bicep
   // Extracted: Key policies
   - Allowed regions: West Europe only
   - Naming convention enforcement
   - Mandatory tags: Environment, CostCenter, Owner
   - NSG required on all subnets
   ```

5. **Generate populated HLD**:
   - Use template structure
   - Fill in extracted details
   - Add placeholders for diagrams
   - Mark sections needing review

6. **Create output directory**:
   ```bash
   mkdir -p Architecture/Customer/contoso/hld
   ```

7. **Write HLD file**:
   - Path: `Architecture/Customer/contoso/hld/azure-landing-zone-hld.md`

8. **Confirm completion**:
   ```
   ✓ Customer HLD generated successfully!

   Location: Architecture/Customer/contoso/hld/azure-landing-zone-hld.md

   Generated Content:
   - Management Groups: Platform (Identity, Connectivity, Management) + Landing Zones
   - Network Topology: Hub-Spoke
   - Hub VNet: 10.0.0.0/16 (westeurope)
   - Spoke VNets: 10.10.x.0/16 (production), 172.16.x.0/16 (non-production)
   - Security: Azure Firewall, NSGs, Defender for Cloud
   - Policies: 15 policies extracted
   - Primary Region: West Europe

   ⚠ Review Required:
   - Section 1.1: Background - Add business context
   - Section 2.2: Architecture diagram placeholder
   - Section 5.1: Identity services - Verify domain services setup
   - Section 7.2: Backup and DR - Specify RPO/RTO requirements

   Next Steps:
   1. Review all sections marked [REVIEW REQUIRED]
   2. Create architecture diagrams
   3. Add business context and justification
   4. Validate against actual implementation
   5. Obtain stakeholder approval
   ```

### Generated HLD Content Sample

**Document Properties**:
```yaml
Document: High-Level Design
Project: Azure Landing Zone
Client: Contoso
Version: 1.0
Date: 2026-01-07
Author: AI-Generated (Requires Review)
Status: Draft
```

**Network Design Section**:
```markdown
### 4.1 Network Topology

**Topology Type**: Hub-Spoke

**Justification**: Hub-spoke topology provides centralized security and
connectivity while maintaining workload isolation. The hub contains shared
services (Azure Firewall, VPN Gateway, Azure Bastion) that serve all spoke VNets.

**Hub Location**: Connectivity subscription (10.0.0.0/16, westeurope)

**Spoke VNets**:
- Production workloads: 10.10.x.0/16 range
- Non-production workloads: 172.16.x.0/16 range
- Each spoke peers to hub for centralized security inspection

[DIAGRAM: Insert hub-spoke topology diagram]
```

---

## Example 3: Generate HLD for Terraform Infrastructure

### Scenario
You have a Terraform-based network infrastructure for customer "Fabrikam" and want to document just the networking components.

### Repository Structure
```
infrastructure/
├── terraform/
│   └── networking/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── hub.tf
│       ├── spoke.tf
│       └── peering.tf
```

### User Request
```
/hld-generator --customer fabrikam --project network-infrastructure --path infrastructure/terraform/networking
```

### Skill Actions

1. **Parse arguments**:
   - Customer: `fabrikam`
   - Project: `network-infrastructure`
   - Path: `infrastructure/terraform/networking` (specific path to analyze)

2. **Read standards** (same as before)

3. **Discover files in specified path**:
   ```bash
   Glob: infrastructure/terraform/networking/**/*.tf

   Results:
   - infrastructure/terraform/networking/main.tf
   - infrastructure/terraform/networking/variables.tf
   - infrastructure/terraform/networking/hub.tf
   - infrastructure/terraform/networking/spoke.tf
   - infrastructure/terraform/networking/peering.tf
   ```

4. **Analyze Terraform code**:

   **From variables.tf**:
   ```hcl
   // Extracted: IP ranges and naming
   variable "hub_vnet_address_space" {
     default = ["10.0.0.0/16"]
   }

   variable "spoke_vnet_ranges" {
     default = {
       prod = ["10.10.0.0/16", "10.11.0.0/16"]
       dev  = ["172.16.0.0/16", "172.17.0.0/16"]
     }
   }

   variable "primary_region" {
     default = "westeurope"
   }
   ```

   **From hub.tf**:
   ```hcl
   // Extracted: Hub configuration
   resource "azurerm_virtual_network" "hub" {
     name                = "vnet-hub-p-weu-001"
     address_space       = var.hub_vnet_address_space
     location            = var.primary_region
   }

   resource "azurerm_subnet" "firewall" {
     name                 = "AzureFirewallSubnet"
     address_prefixes     = ["10.0.1.0/24"]
   }

   resource "azurerm_firewall" "hub" {
     name                = "fw-hub-p-weu-001"
   }
   ```

5. **Generate HLD focused on networking**:
   - Emphasize network design sections (4.x)
   - Include relevant management groups and subscriptions context
   - Other sections have placeholders with guidance

6. **Write to customer directory**:
   ```
   Architecture/Customer/fabrikam/hld/network-infrastructure-hld.md
   ```

### Output
```
✓ Customer HLD generated successfully!

Location: Architecture/Customer/fabrikam/hld/network-infrastructure-hld.md

Extracted Network Details:
- Hub VNet: 10.0.0.0/16 (westeurope)
  - AzureFirewallSubnet: 10.0.1.0/24
  - GatewaySubnet: 10.0.2.0/24
  - AzureBastionSubnet: 10.0.3.0/24
- Production Spokes: 10.10.0.0/16, 10.11.0.0/16
- Development Spokes: 172.16.0.0/16, 172.17.0.0/16
- Network Security: Azure Firewall enabled
- Connectivity: VPN Gateway configured

Focus: This HLD emphasizes network design. Other sections include guidance
for manual completion.

Next Steps:
1. Review network topology section (4.x)
2. Add business context to introduction
3. Create network diagram
4. Complete platform subscriptions section
```

---

## Example 4: No Infrastructure Code Available - Fallback to Template

### Scenario
User requests customer HLD but no infrastructure code exists in the repository.

### User Request
```
/hld-generator --customer acme --project new-landing-zone
```

### Skill Actions

1. **Search for infrastructure files**:
   ```bash
   Glob: **/*.bicep
   Glob: **/*.tf

   Results: No files found
   ```

2. **Detect no code available**:
   ```
   ⚠ No infrastructure code found in repository
   Falling back to template mode
   ```

3. **Generate template with customer context**:
   - Use template structure
   - Pre-fill customer name: "Acme"
   - Pre-fill project name: "New Landing Zone"
   - Keep all other sections as [TO BE COMPLETED]

4. **Save to customer directory**:
   ```bash
   mkdir -p Architecture/Customer/acme/hld
   ```
   Write: `Architecture/Customer/acme/hld/new-landing-zone-hld.md`

5. **Inform user**:
   ```
   ℹ No infrastructure code found - template HLD created instead

   Location: Architecture/Customer/acme/hld/new-landing-zone-hld.md

   This is a blank template with customer/project names pre-filled.
   Please complete all [TO BE COMPLETED] sections manually.

   Tip: Generate infrastructure code first using:
   - /azure-landingzone-generator
   - /azure-workload-generator

   Then regenerate the HLD to auto-populate from code.
   ```

---

## Example 5: Handling IP Address Discrepancies

### Scenario
Infrastructure code uses IP ranges that don't align with the standard IP addressing scheme.

### Code Analysis
```bicep
// From code:
var hubVnetRange = '192.168.0.0/16'  // Non-standard range
var spokeVnetRange = '192.168.10.0/24'  // Too small for production
```

### Expected from ip-addressing-scheme.md
```
Platform subscriptions: 10.0.0.0/16 - 10.3.0.0/16
Production workloads: 10.10.0.0/16 onwards
```

### Generated HLD Section
```markdown
### 4.2 IP Addressing

**Current IP Allocation**:

| Subscription | VNet | IP Range | Notes |
|--------------|------|----------|-------|
| Connectivity (Hub) | vnet-hub-p-weu-001 | 192.168.0.0/16 | ⚠ [REVIEW: Non-standard range] |
| Workload Spoke 1 | vnet-app1-p-weu-001 | 192.168.10.0/24 | ⚠ [REVIEW: May be too small] |

**⚠ IP Addressing Review Required**:

The current IP allocation does not follow the organization's standard IP
addressing scheme documented in [IP Addressing Scheme](../../docs/standards/ip-addressing-scheme.md).

**Standard Ranges**:
- Platform subscriptions: 10.0.0.0/16 - 10.3.0.0/16
- Production workloads: 10.10.0.0/16 onwards
- Non-production: 172.16.0.0/12

**Actual Implementation**:
- Using 192.168.0.0/16 range for hub
- Using /24 subnets for production workloads

**Recommendation**: Review with network architect to determine if:
1. This is an intentional exception (document justification)
2. IP ranges should be migrated to standard allocation
3. IP addressing scheme should be updated to accommodate this design

**Detailed IP Allocation**: See [IP Addressing Scheme](../../docs/standards/ip-addressing-scheme.md)
```

### User Notification
```
✓ Customer HLD generated with warnings

⚠ IP Addressing Issues Detected:
- Hub VNet uses 192.168.0.0/16 (expected: 10.0.x.0/16)
- Spoke VNets use /24 ranges (may be too small for production)
- See section 4.2 for detailed review notes

Action Required:
- Review IP addressing discrepancies with network architect
- Document justification if intentional
- Consider migration to standard ranges if needed
```

---

## Example 6: Multi-Step Workflow

### Scenario
Complete workflow from code generation to HLD documentation.

### Step 1: Generate Infrastructure Code
```
/azure-landingzone-generator --customer northwind --env production
```
Output: Bicep files in `infrastructure/bicep/`

### Step 2: Generate HLD from Code
```
/hld-generator --customer northwind --project production-landing-zone
```
Output: `Architecture/Customer/northwind/hld/production-landing-zone-hld.md`

### Step 3: Review and Customize
- Open generated HLD
- Fill in business context (Section 1.1)
- Create architecture diagrams (Sections 2.2, 3.1, 4.1)
- Review auto-generated content
- Add compliance requirements (Section 10.1)

### Step 4: Update Version
- Make revisions based on stakeholder feedback
- Update version history table
- Change status from "Draft" to "Final"

### Step 5: Create LLD Documents
- Use HLD as reference
- Create detailed Low-Level Design documents
- Include implementation details not in HLD

---

## Tips and Best Practices

### Before Generating Customer HLD

1. **Ensure code quality**:
   - Infrastructure code should follow naming conventions
   - Use consistent patterns across modules
   - Include comments explaining design decisions

2. **Structure code logically**:
   - Organize by design area (management, networking, security)
   - Use clear module names
   - Maintain consistent variable naming

3. **Include metadata**:
   - Add tags to resources
   - Use descriptive resource names
   - Document non-obvious decisions in comments

### After Generating HLD

1. **Always review generated content**:
   - Verify extracted details are accurate
   - Fill in business context
   - Add justifications for design decisions

2. **Create diagrams**:
   - Use official Azure icons
   - Keep diagrams simple and clear
   - Include in sections 2.2, 3.1, 4.1

3. **Validate against standards**:
   - Cross-check naming against naming-convention.md
   - Verify IP ranges against ip-addressing-scheme.md
   - Ensure compliance with hld-template-standard.md

4. **Get stakeholder approval**:
   - Review with cloud architect
   - Present to client/stakeholders
   - Update based on feedback

### Common Customizations

**Adding Custom Sections**:
```markdown
## 11. Integration Architecture

[Add details about how this landing zone integrates with existing systems]
```

**Expanding Security Section**:
```markdown
### 6.3 Data Protection

[Add specific data protection and privacy requirements]
```

**Adding Decision Log**:
```markdown
## Appendix B: Architecture Decision Records

| Decision | Options Considered | Choice | Rationale |
|----------|-------------------|--------|-----------|
| Network topology | Hub-Spoke vs vWAN | Hub-Spoke | ... |
```

---

## Troubleshooting

### Issue: HLD Too Detailed

**Problem**: Generated HLD includes implementation details like specific subnet IPs, VM SKUs, etc.

**Solution**:
1. Review against hld-template-standard.md section "What Does NOT Belong in HLD"
2. Remove configuration details
3. Keep only high-level ranges, architecture patterns, and design decisions
4. Move detailed specs to separate LLD documents

### Issue: Missing Context

**Problem**: Auto-generated HLD lacks business justification and project background.

**Solution**:
This is expected - the skill cannot extract:
- Why the project exists
- Business drivers and requirements
- Stakeholder needs
- Project constraints

**Action**: Manually complete:
- Section 1.1: Background
- Section 1.3: Scope (refine based on actual requirements)
- Section 2.1: Design Principles (validate and expand)

### Issue: Architecture Not Detected

**Problem**: Skill couldn't determine network topology or management group structure.

**Solution**:
Check your code structure:
- Is it modular and well-organized?
- Are resources clearly named?
- Are there peering relationships defined?

If code is complex or non-standard:
- Generate template instead
- Manually complete based on code review
- Consider refactoring code for clarity

---

## Summary

The hld-generator skill provides:

✓ **Template Mode**: Professional HLD template ready to customize
✓ **Customer Mode**: Auto-populated HLD from infrastructure code
✓ **Standards Compliance**: Follows hld-template-standard.md
✓ **Intelligent Analysis**: Extracts architecture from Bicep/Terraform
✓ **Quality Validation**: Flags discrepancies and missing information
✓ **Structured Output**: Organized directory structure for documentation

**Remember**: Generated HLDs are a starting point. Always review, customize, and validate with stakeholders before finalizing.
