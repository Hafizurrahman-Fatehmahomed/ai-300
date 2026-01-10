# Documentation Index

## Overview

This directory contains the enterprise standards and guidelines for Azure infrastructure design and implementation.

## Standards Documentation

### Foundational Standards

- **[Naming Convention Standard](standards/naming-convention.md)**
  - Azure resource naming patterns for all services
  - Character limits and restrictions
  - Tagging strategy and mandatory tags
  - Management group hierarchy standards
  - **Load when:** Generating any Azure resource names

- **[IP Addressing Scheme](standards/ip-addressing-scheme.md)**
  - Hub-spoke topology design patterns
  - Subscription-based VNet allocation
  - Platform vs workload IP ranges
  - Subnet sizing and environment-specific address spaces
  - **Load when:** Designing network topologies or virtual networks

### Documentation Standards

- **[High-Level Design (HLD) Template Standard](standards/hld-template-standard.md)**
  - Structure and content requirements for HLD documents
  - Strategic architecture and design decisions ("What" and "Why")
  - Minimum required sections and best practices
  - **Use when:** Creating architecture documentation for Azure Landing Zones

- **[Low-Level Design (LLD) Template Standard](standards/lld-template-standard.md)**
  - Structure and content requirements for LLD documents
  - Technical implementation details and specifications ("How")
  - Per-subscription or per-landing-zone detailed designs
  - **Use when:** Creating technical implementation documentation

## Quick Reference Values

Use these values without needing to load full documents:

| Setting | Value |
|---------|-------|
| **Default Region** | `weu` (West Europe) |
| **Environment Codes** | `d` (dev), `t` (test), `a` (acceptance), `p` (production) |
| **Platform IP Range** | 10.0.0.0/16 - 10.3.0.0/16 |
| **Workload IP Range** | 10.10.0.0/16 onwards (incrementally assigned) |
| **Non-Prod IP Range** | 172.16.0.0/12 |

## Mandatory Resource Tags

All Azure resources must include these tags:
- `Environment`
- `CostCenter`
- `Owner`
- `ManagedBy`
- `Workload`
- `Criticality`

## Using This Documentation

### For AI Assistants

1. Always load `INDEX.md` first for navigation
2. Load specific standard documents only when relevant to the current task
3. Use Quick Reference Values for common lookups
4. Validate all generated code against applicable standards

### For Human Users

Start with the foundational standards to understand the design principles, then reference specific standards as needed for your infrastructure work.
