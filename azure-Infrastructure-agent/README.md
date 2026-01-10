# Azure Infrastructure DevOps Automation Agent

An AI-powered Azure infrastructure automation agent designed to assist cloud engineers in designing, coding, deploying, and managing enterprise Azure landing zones and workloads.

## Demo

[![Azure Infrastructure Agent Demo](https://img.youtube.com/vi/VX5bBthYdeE/maxresdefault.jpg)](https://youtu.be/VX5bBthYdeE)

> Click the image above to watch how the project works

## Overview

This agent serves as an intelligent assistant for cloud infrastructure teams, helping to:

- **Design & Architect** - Azure landing zones following enterprise best practices
- **Generate IaC** - Infrastructure-as-Code templates (Bicep, Terraform)
- **Automate Deployments** - Multi-environment deployment workflows
- **Manage Infrastructure** - Complex multi-environment infrastructure operations
- **Provide Guidance** - Azure best practices and governance recommendations

## Core Technologies

| Category | Technologies |
|----------|-------------|
| **Infrastructure as Code** | Bicep, Terraform, Ansible |
| **Development** | Python, React |
| **Cloud Platform** | Azure (Cloud, Hybrid, On-Premises) |

## Key Capabilities

### 1. Design & Architecture
- Azure landing zone design patterns
- Hub-spoke and Virtual WAN architectures
- Network topology planning
- Security and compliance frameworks
- Resource organization and governance

### 2. Code Generation
- Bicep modules and templates
- Terraform configurations
- Ansible playbooks
- Python automation scripts
- CI/CD pipeline definitions

### 3. Deployment Automation
- Multi-environment deployments
- Blue-green and canary strategies
- Rollback capabilities
- Drift detection and remediation

### 4. Management & Operations
- Resource monitoring and alerting
- Cost optimization recommendations
- Security posture assessment
- Compliance validation
- Infrastructure health checks

## Target Users

- Cloud Engineers
- DevOps Engineers
- Infrastructure Architects
- Platform Engineers
- SRE Teams

## Project Structure

```
azure-Infrastructure-agent/
├── .claude/
│   ├── agents/                           # Specialized AI agents
│   │   ├── AGENTS-INDEX.md
│   │   ├── azure-bicep-specialist.md     # Bicep IaC expert
│   │   ├── azure-terraform-specialist.md # Terraform IaC expert
│   │   ├── azure-researcher.md           # Azure documentation researcher
│   │   ├── bicep-workload-developer.md   # Bicep workload generator
│   │   ├── terraform-workload-developer.md # Terraform workload generator
│   │   ├── hld-writer.md                 # High-Level Design document writer
│   │   └── lld-writer.md                 # Low-Level Design document writer
│   │
│   ├── hooks/                            # Validation hooks
│   │   ├── HOOKS-INDEX.md
│   │   ├── validate-bicep.sh             # Bicep syntax validation
│   │   ├── validate-terraform.sh         # Terraform syntax validation
│   │   └── validate-naming.sh            # Naming convention validation
│   │
│   ├── skills/                           # AI agent skills
│   │   ├── SKILLS-INDEX.md
│   │   ├── azure-landingzone-generator/  # Generate Azure landing zones
│   │   │   ├── SKILL.md
│   │   │   ├── REFERENCE.md
│   │   │   ├── EXAMPLES.md
│   │   │   └── templates/
│   │   ├── azure-workload-generator/     # Generate Azure workloads
│   │   │   └── SKILL.md
│   │   ├── hld-generator/                # Generate HLD documents
│   │   │   ├── SKILL.md
│   │   │   ├── EXAMPLES.md
│   │   │   └── templates/
│   │   ├── lld-generator/                # Generate LLD documents
│   │   │   ├── SKILL.md
│   │   │   └── EXAMPLES.md
│   │   ├── browsing-with-playwright/     # Web browsing automation
│   │   │   ├── SKILL.md
│   │   │   ├── references/
│   │   │   └── scripts/
│   │   ├── fetching-library-docs/        # Library documentation fetcher
│   │   │   ├── SKILL.md
│   │   │   ├── references/
│   │   │   └── scripts/
│   │   └── skill-maker/                  # Create new skills
│   │       └── SKILL.md
│   │
│   ├── settings.json                     # Claude Code settings
│   └── ARCHITECTURE-OPTIMIZATION.md
│
├── docs/
│   └── INDEX.md                          # Documentation index
├── CLAUDE.md                             # Agent instructions
└── README.md                             # This file
```

## Azure Landing Zone Principles

This agent follows Microsoft's Cloud Adoption Framework and implements:

- **Enterprise-Scale Architecture** - Following Microsoft's best practices
- **Policy-Driven Governance** - Azure Policy for compliance
- **Identity and Access Management** - Centralized Azure AD integration
- **Network Topology** - Hub-spoke or Virtual WAN designs
- **Management and Monitoring** - Centralized logging and monitoring
- **Business Continuity** - Backup and disaster recovery strategies
- **Security** - Defense in depth approach

## Best Practices

### Security
- Never hardcode secrets or credentials
- Use Azure Key Vault for sensitive data
- Implement least privilege access (RBAC)
- Enable encryption at rest and in transit

### Reliability
- Design for high availability
- Implement proper backup and disaster recovery
- Use infrastructure redundancy
- Plan for failure scenarios

### Operations
- Enable comprehensive logging and monitoring
- Implement Infrastructure as Code for all resources
- Use git for version control
- Document architecture decisions

## Development Workflow

1. Design infrastructure architecture
2. Generate IaC templates
3. Validate templates and configurations
4. Test in non-production environments
5. Deploy through automated pipelines
6. Monitor and optimize

## License

This project is proprietary software.

## Contributing

Please contact the project maintainers for contribution guidelines.
