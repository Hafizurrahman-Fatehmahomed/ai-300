# Skills Quick Reference

## Overview

Custom skills extend Claude Code functionality. This index helps identify which skill to use without loading full skill documentation.

**How to Use:** Invoke skills using the `Skill` tool, not by loading files directly.

---

## Available Skills

### 1. browsing-with-playwright
**Purpose:** Automated web browsing and interaction

**When to Use:**
- Need to interact with web pages
- Scrape dynamic content
- Test web applications
- Fill forms or click buttons

**Invoke:** `Skill` tool with `skill="browsing-with-playwright"`

**Location:** `.claude/skills/browsing-with-playwright/`

---

### 2. fetching-library-docs
**Purpose:** Retrieve up-to-date library documentation via Context7

**When to Use:**
- Need latest documentation for npm packages, Python libraries, etc.
- Working with third-party libraries
- Verifying API usage

**Invoke:** `Skill` tool with `skill="fetching-library-docs"`

**Location:** `.claude/skills/fetching-library-docs/`

---

### 3. azure-landingzone-generator
**Purpose:** Generate production-ready Azure Landing Zones following Microsoft CAF

**When to Use:**
- Creating Azure landing zones (hub-spoke topology)
- Generating Bicep or Terraform infrastructure code
- Building connectivity hubs, identity/management/security spokes
- Setting up CAF-compliant Azure subscriptions
- Need enterprise-scale Azure architecture

**Invoke:** `Skill` tool with `skill="azure-landingzone-generator"`

**Location:** `.claude/skills/azure-landingzone-generator/`

**Key Commands:**
- `/azure-landingzone-generator customer <code>` - Full landing zone
- `/azure-landingzone-generator hub <code>` - Connectivity hub
- `/azure-landingzone-generator spoke <code> <type>` - Spoke subscription
- `/azure-landingzone-generator validate <code>` - Validate compliance

---

### 4. skill-maker
**Purpose:** Generate new production-ready Claude Code skills

**When to Use:**
- Creating new custom skills
- Scaffolding skill structure
- Following official skill standards

**Invoke:** `Skill` tool with `skill="skill-maker"`

**Location:** `.claude/skills/skill-maker/`

---

## Creating New Skills

**Process:**
1. Use `skill-maker` skill to generate scaffold
2. Customize for specific use case
3. Test thoroughly
4. Add entry to this index

---

## Token Management Best Practices

**Important:**
- ✅ Use the `Skill` tool to invoke skills
- ✅ Reference this index to know what's available
- ❌ Don't manually read skill files into context
- ❌ Don't load `SKILL.md` files unless developing/debugging

**Why:** Skills are self-contained and manage their own context when invoked.

---

## Skill Details

For detailed documentation on each skill, see:
- `[skill-name]/SKILL.md` - Full skill documentation
- `[skill-name]/references/` - Reference materials (if applicable)

**Only load these when:**
- Developing new skills
- Debugging existing skills
- Understanding skill implementation details
