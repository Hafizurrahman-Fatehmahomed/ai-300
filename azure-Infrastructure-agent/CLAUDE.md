# Azure Infrastructure DevOps Automation Agent

## Project Overview

This is an AI-powered Azure infrastructure DevOps automation agent designed to assist cloud engineers in designing, coding, deploying, and managing enterprise Azure landing zones and workloads across cloud, hybrid, and on-premises environments.

## Purpose

The agent serves as an intelligent assistant for cloud infrastructure teams, helping to:
- Design and architect Azure landing zones following enterprise best practices
- Generate infrastructure-as-code (IaC) templates
- Automate deployment workflows
- Manage complex multi-environment infrastructure
- Provide guidance on Azure best practices and governance

## Core Technologies

### Infrastructure as Code
- **Bicep**: Azure-native declarative language for infrastructure
- **Terraform**: Multi-cloud infrastructure provisioning
- **Ansible**: Configuration management and automation

### Development Stack
- **Python**: Backend automation, scripting, and orchestration
- **React**: Frontend user interface for the agent

### Cloud Platform
- **Azure**: Primary cloud platform
- Hybrid and on-premises integration capabilities

## Target Users

- Cloud Engineers
- DevOps Engineers
- Infrastructure Architects
- Platform Engineers
- SRE Teams

## Key Capabilities

### 1. Design & Architecture
- Azure landing zone design patterns
- Hub-spoke and virtual WAN architectures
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

## Environment Scope

- **Cloud**: Native Azure resources and services
- **Hybrid**: Azure Arc-enabled infrastructure
- **On-Premises**: Connected datacenter resources

## Reference Documentation

**CRITICAL**: All code generation and infrastructure design must follow these standards:

- **[Naming Convention Standard](docs/standards/naming-convention.md)** - Comprehensive Azure resource naming standards
  - Resource naming patterns for all Azure services
  - Character limits and restrictions
  - Tagging strategy and mandatory tags
  - Management group hierarchy standards

- **[IP Addressing Scheme](docs/standards/ip-addressing-scheme.md)** - Network topology and IP allocation strategy
  - Hub-spoke topology design patterns
  - Subscription-based VNet allocation
  - Platform vs workload IP ranges
  - Subnet sizing guidelines
  - Environment-specific address spaces
  - Peering and routing requirements

When generating any code, documentation, or infrastructure:
1. **ALWAYS** reference the naming convention document first
2. **ALWAYS** reference the IP addressing scheme for network designs
3. Validate all resource names against documented patterns
4. Ensure IP ranges align with subscription and environment model
5. Respect character limits and network size constraints
6. Apply mandatory tags as defined
7. Follow environment codes: `d` (dev), `t` (test), `a` (acceptance), `p` (production)
8. Use default region `weu` (West Europe) unless specified otherwise

## Project Structure

(To be populated as the project develops)

## Coding Standards

### Infrastructure as Code
- Follow Azure Well-Architected Framework principles
- Use modular, reusable code patterns
- **Implement proper tagging and naming conventions** (see [docs/standards/naming-convention.md](docs/standards/naming-convention.md))
- All resource names MUST follow the documented naming standards
- Apply mandatory tags: Environment, CostCenter, Owner, ManagedBy, Workload, Criticality
- Include comprehensive documentation in templates

### Python
- Follow PEP 8 style guidelines
- Use type hints for better code clarity
- Implement error handling and logging
- Write unit tests for critical functions

### React
- Use functional components and hooks
- Follow React best practices
- Implement proper state management
- Ensure responsive design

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

## Azure Landing Zone Principles

- **Enterprise-Scale Architecture**: Follow Microsoft's Cloud Adoption Framework
- **Policy-Driven Governance**: Azure Policy for compliance
- **Identity and Access Management**: Centralized AAD integration
- **Network Topology**: Hub-spoke or Virtual WAN designs
- **Management and Monitoring**: Centralized logging and monitoring
- **Business Continuity**: Backup and disaster recovery strategies
- **Security**: Defense in depth approach

## Development Workflow

1. Design infrastructure architecture
2. Generate IaC templates
3. Validate templates and configurations
4. Test in non-production environments
5. Deploy through automated pipelines
6. Monitor and optimize

## Notes for AI Assistant

When working on this project:
- **ALWAYS consult [docs/standards/naming-convention.md](docs/standards/naming-convention.md) before generating any Azure resource names**
- **ALWAYS consult [docs/standards/ip-addressing-scheme.md](docs/standards/ip-addressing-scheme.md) before designing network topologies**
- Each subscription has its own dedicated VNet - do NOT use centralized IP ranges for all workloads
- Platform subscriptions use 10.0.0.0/16 - 10.3.0.0/16 ranges
- Workload subscriptions use 10.10.0.0/16 onwards (incrementally assigned)
- Non-production environments use 172.16.0.0/12 ranges
- Prioritize security and compliance in all recommendations
- Follow Azure best practices and Well-Architected Framework
- Generate production-ready, enterprise-grade code
- Consider cost optimization in design decisions
- Ensure all infrastructure is reproducible via IaC
- Include proper error handling and validation
- Document complex logic and architectural decisions
- Consider multi-region and disaster recovery scenarios
- Validate all generated names against character limits and restrictions
- Apply mandatory tags on all resources
