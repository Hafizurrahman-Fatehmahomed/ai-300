# HLD Generator Skill

Professional High-Level Design (HLD) document generator for Azure infrastructure projects.

## Overview

This skill generates enterprise-grade HLD documents following the standards defined in `docs/standards/hld-template-standard.md`. It supports two modes:

1. **Template Mode**: Creates a blank HLD template for manual completion
2. **Customer Mode**: Analyzes existing Bicep/Terraform code to generate populated HLD documents

## Quick Start

### Generate a Template HLD
```
/hld-generator
```
or
```
/hld-generator --template
```

**Output**: `Architecture/Templates/HLD/hld-template.md`

### Generate Customer HLD from Code
```
/hld-generator --customer <customercode> --project <project-name>
```

**Example**:
```
/hld-generator --customer contoso --project azure-landing-zone
```

**Output**: `Architecture/Customer/contoso/hld/azure-landing-zone-hld.md`

### Generate HLD from Specific Code Path
```
/hld-generator --customer fabrikam --project network-infra --path infrastructure/terraform/networking
```

## Arguments

| Argument | Description | Required | Example |
|----------|-------------|----------|---------|
| `--customer` | Customer identifier | For customer mode | `contoso`, `fabrikam` |
| `--project` | Project name | For customer mode | `azure-landing-zone` |
| `--path` | Specific code path to analyze | Optional | `infrastructure/bicep` |
| `--template` | Force template mode | Optional | - |

## Features

### Auto-Detection
- Automatically detects mode based on arguments
- Falls back to template if no infrastructure code found
- Analyzes both Bicep and Terraform files

### Deep Code Analysis
Extracts architecture details from code:
- Management group hierarchy
- Subscription strategy
- Network topology (hub-spoke, vWAN)
- IP address ranges
- Security controls and policies
- Naming conventions
- Governance policies
- Monitoring configuration

### Standards Compliance
References and validates against:
- `docs/standards/hld-template-standard.md` - HLD structure
- `docs/standards/naming-convention.md` - Naming patterns
- `docs/standards/ip-addressing-scheme.md` - IP allocation

### Quality Assurance
- Validates extracted data against standards
- Flags discrepancies for review
- Marks sections requiring manual completion
- Includes diagram placeholders
- Provides next-step guidance

## File Structure

```
.claude/skills/hld-generator/
├── SKILL.md              # Main skill instructions
├── EXAMPLES.md           # Detailed usage examples
├── README.md             # This file
└── templates/
    └── hld-template.md   # Pre-built HLD template
```

## Output Structure

### Template Mode
```
Architecture/
└── Templates/
    └── HLD/
        └── hld-template.md
```

### Customer Mode
```
Architecture/
└── Customer/
    └── <customercode>/
        └── hld/
            └── <project-name>-hld.md
```

## HLD Document Structure

Generated HLDs include all required sections:

1. **Document Properties** - Metadata and version history
2. **Introduction** - Background, purpose, scope
3. **Architecture Overview** - Principles, diagrams, description
4. **Management Groups** - Hierarchy and subscription strategy
5. **Network Design** - Topology, IP addressing, connectivity, DNS
6. **Identity and Access** - Identity services and access control
7. **Security and Governance** - Security layers and policies
8. **Monitoring** - Monitoring and backup/DR strategy
9. **Azure Region** - Region selection and justification
10. **Naming Convention** - Naming standards summary
11. **Optional Sections** - Compliance, cost, migration, risks
12. **References** - Links to standards and Microsoft resources

## What Gets Extracted from Code

### From Bicep Files
- Management group definitions
- Subscription resources
- VNet and subnet configurations
- Policy assignments and definitions
- Resource naming patterns
- Tags and metadata
- Security resources (Firewall, NSG, Defender)
- Monitoring configuration

### From Terraform Files
- Management group modules
- Network topology and peering
- Variable definitions (IP ranges, naming)
- Policy resources
- Security configurations
- Module structure and organization

## Best Practices

### Before Generation

1. **Organize code logically**:
   - Use clear module names
   - Follow naming conventions
   - Structure by design area

2. **Add code comments**:
   - Explain design decisions
   - Document non-obvious choices
   - Include rationale for configurations

3. **Use consistent patterns**:
   - Apply naming standards throughout
   - Use standard IP ranges
   - Follow tagging requirements

### After Generation

1. **Review all content**:
   - Verify extracted details
   - Complete [TO BE COMPLETED] sections
   - Validate against standards

2. **Add business context**:
   - Fill in background (Section 1.1)
   - Explain project drivers
   - Document requirements

3. **Create diagrams**:
   - Architecture overview (Section 2.2)
   - Management groups (Section 3.1)
   - Network topology (Section 4.1)

4. **Validate compliance**:
   - Check naming against naming-convention.md
   - Verify IPs against ip-addressing-scheme.md
   - Ensure all required sections present

5. **Get approval**:
   - Review with cloud architect
   - Present to stakeholders
   - Update based on feedback

## High-Level Design Principles

HLD focuses on **"What" and "Why"**, not "How":

### ✓ Belongs in HLD
- Architecture patterns (hub-spoke, vWAN)
- Design decisions and rationale
- Network topology
- Security approach
- Governance strategy
- Subscription and management group structure
- High-level IP ranges (not specific subnets)

### ✗ Does NOT Belong in HLD (Goes in LLD)
- Specific IP subnet allocations
- Detailed NSG rules
- VM sizes and SKUs
- Detailed configuration parameters
- Step-by-step procedures
- Resource group names
- Specific resource configurations

## Examples

See [EXAMPLES.md](EXAMPLES.md) for detailed scenarios including:

1. Generate blank HLD template
2. Generate customer HLD from Bicep code
3. Generate HLD from Terraform infrastructure
4. Handle missing infrastructure code
5. Manage IP address discrepancies
6. Complete multi-step documentation workflow

## Troubleshooting

### No Infrastructure Code Found
- Skill falls back to template mode
- Template is created in customer directory with pre-filled customer/project names
- Complete manually or generate infrastructure code first

### Generated HLD Too Detailed
- Review against hld-template-standard.md
- Remove implementation details
- Keep only high-level architecture information
- Move details to separate LLD documents

### Cannot Determine Topology
- Skill adds placeholder with [REVIEW REQUIRED] marker
- Manually complete based on code review
- Consider refactoring code for clarity

### IP Ranges Don't Match Standard
- Skill documents discrepancy in HLD
- Flags section for review
- Suggests validation with network architect
- References ip-addressing-scheme.md

## Requirements

### Standards Documents (must exist)
- `docs/standards/hld-template-standard.md`
- `docs/standards/naming-convention.md`
- `docs/standards/ip-addressing-scheme.md`

### Supported Code Formats
- Azure Bicep (`.bicep`)
- Terraform (`.tf`)
- ARM Templates (`.json`) - limited support

### Output Directories
Created automatically if they don't exist:
- `Architecture/Templates/HLD/`
- `Architecture/Customer/<customercode>/hld/`

## Related Skills

- **azure-landingzone-generator** - Generate infrastructure code that this skill documents
- **azure-workload-generator** - Generate workload infrastructure to document
- **skill-maker** - Create additional documentation skills

## References

- [HLD Template Standard](../../../docs/standards/hld-template-standard.md)
- [Naming Convention Standard](../../../docs/standards/naming-convention.md)
- [IP Addressing Scheme](../../../docs/standards/ip-addressing-scheme.md)
- [Microsoft Cloud Adoption Framework](https://learn.microsoft.com/azure/cloud-adoption-framework/)
- [Azure Landing Zone Architecture](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)

## Version

**Version**: 1.0
**Created**: 2026-01-07
**Last Updated**: 2026-01-07

## Support

For issues or questions:
1. Review [EXAMPLES.md](EXAMPLES.md) for detailed scenarios
2. Check [SKILL.md](SKILL.md) for complete instructions
3. Validate against standards documents
4. Consult hld-template-standard.md for HLD best practices
