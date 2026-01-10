# Agents Quick Reference

## Overview

Custom agents extend Claude Code functionality by providing specialized AI assistants for specific tasks. Each agent has its own context, tools, and skills tailored to its purpose.

**How to Use:** Claude will automatically delegate to these agents based on task context, or you can invoke explicitly by saying "Use the [agent-name] to..."

---

## Agent Architecture

```
.claude/agents/
├── azure-bicep-specialist.md       # Landing zones → Bicep
├── azure-terraform-specialist.md   # Landing zones → Terraform
├── bicep-workload-developer.md     # Workloads → Bicep
├── terraform-workload-developer.md # Workloads → Terraform
├── hld-writer.md                   # High-Level Design docs
├── lld-writer.md                   # Low-Level Design docs
└── azure-researcher.md             # Research & questions
```

---

## Available Agents

### 1. azure-bicep-specialist

| Property | Value |
|----------|-------|
| **Purpose** | Landing zones → Bicep |
| **Tools** | Read, Write, Edit, Glob, Grep, Bash, MS Docs MCP |
| **Skills** | azure-landingzone-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating Azure Landing Zones using Bicep
- Hub-spoke topology design in Bicep
- CAF-compliant infrastructure as Bicep code

**Example:**
```
> Use the azure-bicep-specialist to create a landing zone for customer ABC
```

---

### 2. azure-terraform-specialist

| Property | Value |
|----------|-------|
| **Purpose** | Landing zones → Terraform |
| **Tools** | Read, Write, Edit, Glob, Grep, Bash, MS Docs MCP |
| **Skills** | azure-landingzone-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating Azure Landing Zones using Terraform
- Hub-spoke topology design in Terraform
- CAF-compliant infrastructure as Terraform code

**Example:**
```
> Use the azure-terraform-specialist to create a landing zone for customer XYZ
```

---

### 3. bicep-workload-developer

| Property | Value |
|----------|-------|
| **Purpose** | Workloads → Bicep |
| **Tools** | Read, Write, Edit, Glob, Grep, Bash, MS Docs MCP |
| **Skills** | azure-workload-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating spoke workload infrastructure in Bicep
- VNets, subnets, VMs, data disks as Bicep code
- Workload-specific Azure resources

**Example:**
```
> Use the bicep-workload-developer to create a VM workload for customer ABC
```

---

### 4. terraform-workload-developer

| Property | Value |
|----------|-------|
| **Purpose** | Workloads → Terraform |
| **Tools** | Read, Write, Edit, Glob, Grep, Bash, MS Docs MCP |
| **Skills** | azure-workload-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating spoke workload infrastructure in Terraform
- VNets, subnets, VMs, data disks as Terraform code
- Workload-specific Azure resources

**Example:**
```
> Use the terraform-workload-developer to create a VM workload for customer XYZ
```

---

### 5. hld-writer

| Property | Value |
|----------|-------|
| **Purpose** | High-Level Design docs |
| **Tools** | Read, Write, Edit, Glob, Grep, MS Docs MCP |
| **Skills** | hld-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating architecture overview documents
- Executive-level technical documentation
- Design decisions and rationale documentation

**Example:**
```
> Use the hld-writer to document the architecture for project Alpha
```

---

### 6. lld-writer

| Property | Value |
|----------|-------|
| **Purpose** | Low-Level Design docs |
| **Tools** | Read, Write, Edit, Glob, Grep, MS Docs MCP |
| **Skills** | lld-generator |
| **Model** | Sonnet |

**When to Use:**
- Creating detailed technical specifications
- Resource configurations and parameters
- Implementation-ready documentation

**Example:**
```
> Use the lld-writer to create detailed specs for the network design
```

---

### 7. azure-researcher

| Property | Value |
|----------|-------|
| **Purpose** | Research & questions |
| **Tools** | Read, Glob, Grep, WebSearch, WebFetch, MS Docs MCP, Playwright |
| **Skills** | browsing-with-playwright, fetching-library-docs |
| **Model** | Haiku (fast, cost-efficient) |

**When to Use:**
- Researching Azure best practices
- Comparing Azure services
- Answering Azure-related questions
- Finding official documentation

**Example:**
```
> Use the azure-researcher to explain Azure Firewall vs NSG differences
```

---

## Key Design Features

| Feature | Description |
|---------|-------------|
| **Single Responsibility** | Each agent has one clear purpose |
| **Language Isolation** | Bicep agents only output Bicep, Terraform agents only Terraform |
| **Standards Compliance** | All agents reference naming-convention.md and ip-addressing-scheme.md |
| **MS Learn Integration** | All agents can query official Azure documentation |
| **Clear Separation** | Researcher doesn't generate code, refers to specialists |

---

## MCP Servers Available

| MCP Server | Tools | Purpose |
|------------|-------|---------|
| **Microsoft Learn** | microsoft_docs_search, microsoft_code_sample_search, microsoft_docs_fetch | Official Azure documentation |
| **Playwright** | browser_navigate, browser_snapshot, browser_click, etc. | Web browsing and automation |
| **Context7** | resolve-library-id, query-docs | Library documentation |

---

## Skills Available

| Skill | Purpose |
|-------|---------|
| `azure-landingzone-generator` | Generate Azure Landing Zones (Bicep/Terraform) |
| `azure-workload-generator` | Generate spoke workload infrastructure |
| `hld-generator` | Create High-Level Design documents |
| `lld-generator` | Create Low-Level Design documents |
| `browsing-with-playwright` | Web automation and browsing |
| `fetching-library-docs` | Retrieve library documentation via Context7 |

---

## Agent Workflow

```
┌─────────────────────────────────────────────────────────────────┐
│                        User Request                              │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Claude Code (Main)                           │
│                                                                  │
│  Analyzes request and delegates to appropriate agent             │
└─────────────────────────────────────────────────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
┌───────────────┐       ┌───────────────┐       ┌───────────────┐
│  Research?    │       │  Code Gen?    │       │  Docs Gen?    │
│               │       │               │       │               │
│  azure-       │       │  bicep-* or   │       │  hld-writer   │
│  researcher   │       │  terraform-*  │       │  lld-writer   │
└───────────────┘       └───────────────┘       └───────────────┘
        │                       │                       │
        ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Tools & Skills                               │
│                                                                  │
│  MS Docs MCP │ Playwright │ Context7 │ Skills │ Bash            │
└─────────────────────────────────────────────────────────────────┘
```

---

## Best Practices

1. **Be Explicit** - When you need a specific agent, invoke it by name
2. **Right Tool for the Job** - Use researchers for questions, specialists for code
3. **Standards First** - All code agents reference naming and IP standards
4. **Verify Output** - Use Bash validation commands (az bicep build, terraform validate)

---

## Token Management

- Agents run in separate context windows
- Main conversation stays focused
- Skills are loaded only when invoked
- MCP tools provide targeted information retrieval

---

## File Locations

| Type | Location |
|------|----------|
| **Agents** | `.claude/agents/` |
| **Skills** | `.claude/skills/` |
| **Standards** | `docs/standards/` |
| **Settings** | `.claude/settings.local.json` |
