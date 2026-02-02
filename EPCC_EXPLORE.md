# Exploration: Knowledge-Lab Skill Enhancement

**Date**: 2026-02-01 | **Scope**: Medium | **Status**: Complete

## 1. Foundation (What exists)

### Current `/knowledge-lab` Skill

**Location**: `~/.claude/commands/knowledge-lab.md`

**Current capabilities**:
- Generate lab packages from templates
- Create README with CLT structure (5 sections)
- Generate starter code with TODOs (Python-focused)
- Create pytest test suites
- Generate devcontainer.json for Codespaces
- Generate Coder.com Terraform templates
- Validate labs against 100-point rubric

**Current limitations**:
- **Approach**: Only supports code-based labs (Python with TODOs)
- **Tools**: No CLI/ClickOps approach option
- **Screenshots**: No Playwright integration for visual documentation
- **Validation**: Does not check screenshot-instruction consistency

## 2. New Patterns to Incorporate (From ElastiCache Labs)

### 2.1 Lab Approaches

Based on the RD-02 lab work, we identified **three distinct approaches**:

| Approach | Description | Use Case |
|----------|-------------|----------|
| **ClickOps** | AWS Console navigation with screenshots | DBAs, SysOps, visual learners |
| **CLI** | AWS CLI commands with validation | DevOps, automation-focused |
| **Code** | Python/Node.js with TODOs (current) | Developers, programmatic access |

### 2.2 ClickOps Lab Structure

```
labs/RD-02/
├── .devcontainer/
│   ├── devcontainer.json      # Codespaces config
│   └── bootstrap.sh           # Environment setup
├── screenshots/               # NEW: Playwright-captured images
│   ├── rd02-01-dashboard.png
│   ├── rd02-02-subnet-groups.png
│   └── ...
├── hints/
│   └── ... (5 levels)
├── README.md                  # Visual walkthrough + CLI exercises
└── validate.sh                # Bash validation script
```

### 2.3 README Structure for ClickOps Labs

```markdown
## 4. Navegacion en Consola AWS (ClickOps)

### Paso A: [Step Name]

1. Navigate to **Service > Section**
2. Click on **Button Name**

![Screenshot Description](screenshots/filename.png)

**Key observations:**
- Point 1
- Point 2

### Paso B: [Next Step]
...
```

### 2.4 Playwright Screenshot Integration

**Workflow**:
1. Navigate to AWS Console URL
2. Authenticate (manual or profile)
3. Capture screenshots at each step
4. Save to `screenshots/` directory
5. Reference in README.md

**Naming convention**: `{module_id}-{step_number}-{description}.png`
- Example: `rd02-05-subnet-group-created.png`

### 2.5 Bootstrap Script Pattern

```bash
#!/bin/bash
# Bootstrap script for {MODULE_ID}: {MODULE_NAME}

set -e

echo "============================================"
echo "  {MODULE_ID}: Bootstrapping Lab Environment"
echo "============================================"

# Remove problematic yarn repository (GPG key issue)
sudo rm -f /etc/apt/sources.list.d/yarn.list 2>/dev/null || true

# Install required tools
sudo apt-get update -qq
sudo apt-get install -y -qq {tools}

# Start local service (Docker)
docker run -d --name {service}-lab -p {port}:{port} {image}

# Verify connection
# ... verification steps ...

# Make validate.sh executable
chmod +x validate.sh 2>/dev/null || true

# Display welcome message
# ... welcome and instructions ...
```

## 3. Validation Enhancement: Screenshot-Instruction Consistency

### The Problem

AWS Console changes frequently. Screenshots become outdated, causing:
- Confusion when UI differs from documentation
- Students unable to follow steps
- Wasted instructor time troubleshooting

### Proposed Solution: Visual Validation with Playwright

Add new validation category to rubric:

| Category | Points | Checks |
|----------|--------|--------|
| **Screenshot Consistency** | 15 | Screenshots match current AWS UI, alt-text accurate, referenced in README |

**Validation Process**:

1. **Reference Check**: Verify all `![...](screenshots/...)` links exist
2. **Freshness Check**: Compare screenshot date vs AWS API version
3. **Content Check**: Use Playwright to navigate same URL, capture new screenshot, compare:
   - Page title matches
   - Key UI elements present
   - Navigation path still valid

### Implementation Approach

```python
# Pseudo-code for screenshot validation
def validate_screenshots(lab_path: str) -> ValidationResult:
    readme = read(f"{lab_path}/README.md")
    screenshots = extract_screenshot_refs(readme)

    results = []
    for screenshot in screenshots:
        # Check file exists
        if not exists(f"{lab_path}/{screenshot.path}"):
            results.append(Error(f"Missing: {screenshot.path}"))
            continue

        # Check freshness (metadata or git history)
        age_days = get_screenshot_age(screenshot.path)
        if age_days > 90:
            results.append(Warning(f"Stale: {screenshot.path} ({age_days} days old)"))

        # Optional: Live comparison with Playwright
        if playwright_available:
            current = capture_current_state(screenshot.aws_url)
            similarity = compare_images(screenshot.path, current)
            if similarity < 0.85:
                results.append(Error(f"UI changed: {screenshot.path}"))

    return ValidationResult(results)
```

## 4. Proposed Changes to `/knowledge-lab` Skill

### 4.1 New Arguments

```bash
# Current
/knowledge-lab generate RD-03

# Enhanced
/knowledge-lab generate RD-03 --approach clickops
/knowledge-lab generate RD-03 --approach cli
/knowledge-lab generate RD-03 --approach code  # default (current behavior)

# Screenshot capture
/knowledge-lab screenshots RD-03              # Capture screenshots with Playwright
/knowledge-lab screenshots RD-03 --refresh    # Re-capture outdated screenshots

# Enhanced validation
/knowledge-lab validate RD-03 --check-screenshots  # Validate screenshot consistency
```

### 4.2 New Sections in Skill File

Add to `knowledge-lab.md`:

```markdown
## Lab Approach Selection

Parse `--approach` from arguments:

| Approach | Template | Tools Required | Validation |
|----------|----------|----------------|------------|
| `clickops` | clickops-lab | Playwright MCP | Screenshots + CLI exercises |
| `cli` | cli-lab | AWS CLI, jq | Bash scripts, validate.sh |
| `code` | code-lab | Python/Node | pytest, TODOs |

### ClickOps Lab Structure

When `--approach clickops`:

1. Generate README with Section 4 as visual walkthrough
2. Create `screenshots/` directory (empty, ready for capture)
3. Generate `bootstrap.sh` with tool installation
4. Create `validate.sh` for CLI exercises

### Screenshot Capture Workflow

When `/knowledge-lab screenshots MODULE_ID`:

1. Check for Playwright MCP availability
2. Load module context (AWS service, URLs to capture)
3. Prompt for AWS credentials/profile
4. Navigate console, capture at each step
5. Save to `screenshots/` with naming convention
6. Update README.md with image references

## Screenshot Validation

Add to 100-point rubric:

| Category | Points | Checks |
|----------|--------|--------|
| **Screenshot Consistency** | 15 | Files exist, referenced correctly, not stale (>90 days) |

Adjust other categories (-3 points each from README, Worked Example, Tests, Hint Chain, Devcontainer).

### Stale Screenshot Detection

Check screenshot freshness:
- Git commit date of screenshot file
- Compare against AWS service changelog
- Flag if >90 days old

### Live UI Comparison (Optional)

If Playwright available:
- Navigate to same AWS URL
- Capture current state
- Compare with stored screenshot
- Report significant differences
```

### 4.3 New Templates

**Template: `clickops-lab`**

```
templates/clickops-lab/
├── .devcontainer/
│   ├── devcontainer.json.template
│   └── bootstrap.sh.template
├── screenshots/
│   └── .gitkeep
├── hints/
│   ├── hint_1_nudge.md.template
│   └── ...
├── README.md.template           # CLT + ClickOps walkthrough
└── validate.sh.template         # CLI validation
```

**Template: `cli-lab`**

```
templates/cli-lab/
├── .devcontainer/
│   ├── devcontainer.json.template
│   └── bootstrap.sh.template
├── hints/
│   └── ...
├── README.md.template           # CLI-focused exercises
├── validate.sh.template         # Comprehensive CLI checks
└── commands/                    # Example CLI commands
    └── setup.sh.template
```

## 5. Additional Requirements: SysOps Labs + Multi-Tenant Support

### 5.1 SysOps Lab Approach

**Características**:
- Enfoque en operaciones de infraestructura
- Heavy CLI usage (no código de aplicación)
- Runbooks como herramienta de orquestación
- Validaciones de estado y troubleshooting

**Estructura propuesta**:

```
labs/RD-02/
├── .devcontainer/
│   ├── devcontainer.json
│   └── bootstrap.sh
├── runbooks/                    # NEW: Runbooks de operaciones
│   ├── 01-setup-infrastructure.sh
│   ├── 02-deploy-cluster.sh
│   ├── 03-validate-deployment.sh
│   ├── 04-scaling-operations.sh
│   └── 05-cleanup.sh
├── scripts/                     # Scripts auxiliares
│   ├── check-limits.sh          # Verificar límites de cuenta
│   ├── generate-names.sh        # Generar nombres únicos
│   └── validate-resources.sh    # Validar recursos creados
├── hints/
├── README.md
└── validate.sh
```

**Runbook Template**:

```bash
#!/bin/bash
# Runbook: 02-deploy-cluster.sh
# Purpose: Deploy ElastiCache Redis cluster
# Prerequisites: 01-setup-infrastructure.sh completed
# Estimated time: 15 minutes

set -e

# ============================================
# CONFIGURATION (auto-populated by bootstrap)
# ============================================
source .lab-config  # Contains STUDENT_ID, RESOURCE_PREFIX, etc.

CLUSTER_NAME="${RESOURCE_PREFIX}-sessions-cache"
SUBNET_GROUP="${RESOURCE_PREFIX}-subnet-group"

# ============================================
# PRE-FLIGHT CHECKS
# ============================================
echo "🔍 Running pre-flight checks..."

# Check AWS credentials
if ! aws sts get-caller-identity &>/dev/null; then
    echo "❌ AWS credentials not configured"
    echo "   Run: aws configure"
    exit 1
fi

# Check subnet group exists
if ! aws elasticache describe-cache-subnet-groups \
    --cache-subnet-group-name "$SUBNET_GROUP" &>/dev/null; then
    echo "❌ Subnet group not found: $SUBNET_GROUP"
    echo "   Run runbook 01-setup-infrastructure.sh first"
    exit 1
fi

# Check service limits
CURRENT_CLUSTERS=$(aws elasticache describe-cache-clusters \
    --query 'length(CacheClusters)' --output text)
if [ "$CURRENT_CLUSTERS" -ge 20 ]; then
    echo "⚠️  Warning: Account has $CURRENT_CLUSTERS clusters"
    echo "   Default limit is 20. Request increase if needed."
fi

echo "✅ Pre-flight checks passed"

# ============================================
# DEPLOYMENT
# ============================================
echo ""
echo "🚀 Creating Redis cluster: $CLUSTER_NAME"

aws elasticache create-replication-group \
    --replication-group-id "$CLUSTER_NAME" \
    --replication-group-description "Lab cluster for ${STUDENT_ID}" \
    --engine redis \
    --engine-version 7.1 \
    --cache-node-type cache.t4g.micro \
    --num-cache-clusters 2 \
    --cache-subnet-group-name "$SUBNET_GROUP" \
    --automatic-failover-enabled \
    --tags Key=Student,Value="${STUDENT_ID}" \
           Key=Lab,Value="${LAB_ID}" \
           Key=CreatedBy,Value="runbook"

echo ""
echo "⏳ Cluster creation initiated. Status: creating"
echo "   Monitor with: aws elasticache describe-replication-groups --replication-group-id $CLUSTER_NAME"
echo ""
echo "📝 Next: Wait for 'available' status, then run runbook 03-validate-deployment.sh"
```

### 5.2 Multi-Tenant Lab Support (1:M)

**Problema**: Múltiples estudiantes en una cuenta AWS causan colisiones de recursos.

**Solución**: Resource naming convention + capacity validation

#### Naming Convention

```
{service}-{purpose}-{account_suffix}-{student_id}

Examples:
- banco-redis-subnet-group-7431-jsmith
- banco-sessions-cache-7431-jsmith
- banco-redis-sg-7431-jsmith
```

**Variables de entorno** (generadas en bootstrap):

```bash
# .lab-config (generated during bootstrap)
export AWS_ACCOUNT_ID="654654327431"
export ACCOUNT_SUFFIX="${AWS_ACCOUNT_ID: -4}"  # Last 4 digits: 7431
export STUDENT_ID="jsmith"                      # From user input or IAM user
export LAB_ID="RD-02"
export RESOURCE_PREFIX="banco-${ACCOUNT_SUFFIX}-${STUDENT_ID}"

# Full resource names
export SUBNET_GROUP_NAME="${RESOURCE_PREFIX}-subnet-group"
export CLUSTER_NAME="${RESOURCE_PREFIX}-cache"
export SECURITY_GROUP_NAME="${RESOURCE_PREFIX}-sg"
```

#### Bootstrap Enhancement

```bash
#!/bin/bash
# Enhanced bootstrap for multi-tenant labs

# ... existing setup ...

# ============================================
# STUDENT IDENTIFICATION
# ============================================
echo ""
echo "🎓 Student Identification"
echo ""

# Try to get student ID from IAM user
IAM_USER=$(aws sts get-caller-identity --query 'Arn' --output text 2>/dev/null | grep -oP '(?<=user/)[^/]+' || echo "")

if [ -n "$IAM_USER" ]; then
    STUDENT_ID="$IAM_USER"
    echo "   Detected IAM user: $STUDENT_ID"
else
    # Prompt for student ID
    read -p "   Enter your student ID (e.g., jsmith): " STUDENT_ID
    STUDENT_ID=$(echo "$STUDENT_ID" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')
fi

if [ -z "$STUDENT_ID" ] || [ ${#STUDENT_ID} -lt 2 ]; then
    echo "❌ Invalid student ID. Must be at least 2 characters."
    exit 1
fi

# ============================================
# CAPACITY VALIDATION
# ============================================
echo ""
echo "🔍 Checking account capacity..."

AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
ACCOUNT_SUFFIX="${AWS_ACCOUNT_ID: -4}"

# Check ElastiCache limits
check_elasticache_limits() {
    local service_quotas=$(aws service-quotas get-service-quota \
        --service-code elasticache \
        --quota-code L-8C95C3F4 \
        --query 'Quota.Value' --output text 2>/dev/null || echo "20")

    local current_clusters=$(aws elasticache describe-cache-clusters \
        --query 'length(CacheClusters)' --output text 2>/dev/null || echo "0")

    local available=$((service_quotas - current_clusters))

    echo "   ElastiCache clusters: $current_clusters / $service_quotas (available: $available)"

    if [ "$available" -lt 2 ]; then
        echo "   ⚠️  WARNING: Limited capacity. Contact instructor."
        return 1
    fi
    return 0
}

# Check VPC limits
check_vpc_limits() {
    local subnet_groups=$(aws elasticache describe-cache-subnet-groups \
        --query 'length(CacheSubnetGroups)' --output text 2>/dev/null || echo "0")

    echo "   Subnet groups: $subnet_groups / 50"

    if [ "$subnet_groups" -ge 45 ]; then
        echo "   ⚠️  WARNING: Approaching subnet group limit."
    fi
}

# Check Security Group limits
check_sg_limits() {
    local sgs=$(aws ec2 describe-security-groups \
        --query 'length(SecurityGroups)' --output text 2>/dev/null || echo "0")

    echo "   Security groups: $sgs / 2500"
}

check_elasticache_limits
check_vpc_limits
check_sg_limits

# ============================================
# GENERATE RESOURCE NAMES
# ============================================
RESOURCE_PREFIX="banco-${ACCOUNT_SUFFIX}-${STUDENT_ID}"

# Save configuration
cat > .lab-config << EOF
# Lab Configuration - Generated $(date)
# DO NOT EDIT MANUALLY

export AWS_ACCOUNT_ID="$AWS_ACCOUNT_ID"
export ACCOUNT_SUFFIX="$ACCOUNT_SUFFIX"
export STUDENT_ID="$STUDENT_ID"
export LAB_ID="RD-02"
export RESOURCE_PREFIX="$RESOURCE_PREFIX"

# Resource Names
export SUBNET_GROUP_NAME="${RESOURCE_PREFIX}-subnet-group"
export CLUSTER_NAME="${RESOURCE_PREFIX}-cache"
export SECURITY_GROUP_NAME="${RESOURCE_PREFIX}-sg"
export PARAMETER_GROUP_NAME="${RESOURCE_PREFIX}-params"
EOF

echo ""
echo "✅ Configuration saved to .lab-config"
echo ""
echo "   Your resource prefix: $RESOURCE_PREFIX"
echo "   Example cluster name: ${RESOURCE_PREFIX}-cache"
```

#### README Adaptation

```markdown
## Importante: Nombres de Recursos

Este lab usa una cuenta compartida. Para evitar conflictos, todos los recursos
deben usar tu prefijo único:

**Tu prefijo**: `${RESOURCE_PREFIX}` (definido en `.lab-config`)

| Recurso | Nombre |
|---------|--------|
| Subnet Group | `${RESOURCE_PREFIX}-subnet-group` |
| Security Group | `${RESOURCE_PREFIX}-sg` |
| Cluster | `${RESOURCE_PREFIX}-cache` |

**Tip**: Los runbooks ya usan estas variables automáticamente.

### Verificar tu configuración

```bash
source .lab-config
echo "Tu prefijo: $RESOURCE_PREFIX"
echo "Tu cluster será: $CLUSTER_NAME"
```
```

#### Validation Script Enhancement

```bash
#!/bin/bash
# validate.sh - Enhanced for multi-tenant

source .lab-config 2>/dev/null || {
    echo "❌ No .lab-config found. Run bootstrap first."
    exit 1
}

echo "============================================"
echo "  Validation: $LAB_ID"
echo "  Student: $STUDENT_ID"
echo "  Prefix: $RESOURCE_PREFIX"
echo "============================================"
echo ""

SCORE=0
TOTAL=0

check() {
    local name="$1"
    local cmd="$2"
    local points="$3"

    TOTAL=$((TOTAL + points))

    if eval "$cmd" &>/dev/null; then
        echo "✅ $name (+$points)"
        SCORE=$((SCORE + points))
    else
        echo "❌ $name (0/$points)"
    fi
}

# Validate resources with correct naming
check "Subnet group exists" \
    "aws elasticache describe-cache-subnet-groups --cache-subnet-group-name $SUBNET_GROUP_NAME" \
    20

check "Security group exists" \
    "aws ec2 describe-security-groups --filters Name=group-name,Values=$SECURITY_GROUP_NAME" \
    15

check "Cluster exists" \
    "aws elasticache describe-replication-groups --replication-group-id $CLUSTER_NAME" \
    25

check "Cluster is available" \
    "aws elasticache describe-replication-groups --replication-group-id $CLUSTER_NAME --query 'ReplicationGroups[0].Status' --output text | grep -q available" \
    20

check "Cluster has correct tags" \
    "aws elasticache list-tags-for-resource --resource-name arn:aws:elasticache:*:$AWS_ACCOUNT_ID:cluster:$CLUSTER_NAME --query 'TagList[?Key==\`Student\`].Value' --output text | grep -q $STUDENT_ID" \
    10

check "Multi-AZ enabled" \
    "aws elasticache describe-replication-groups --replication-group-id $CLUSTER_NAME --query 'ReplicationGroups[0].MultiAZ' --output text | grep -q enabled" \
    10

echo ""
echo "============================================"
echo "  Score: $SCORE / $TOTAL"
echo "============================================"

if [ $SCORE -ge 80 ]; then
    echo "  🎉 PASSED - Great job!"
elif [ $SCORE -ge 60 ]; then
    echo "  ⚠️  PARTIAL - Review failed checks"
else
    echo "  ❌ NEEDS WORK - Check hints/"
fi
```

### 5.3 Service Limits Reference

**ElastiCache Limits** (default, adjustable):

| Resource | Default Limit | Notes |
|----------|---------------|-------|
| Clusters per region | 50 | Request increase via Service Quotas |
| Nodes per cluster | 90 | Cluster mode enabled |
| Subnet groups | 150 | Per account |
| Parameter groups | 150 | Per account |
| Security groups | 2500 | VPC limit |

**Multi-tenant capacity planning**:

```
Students per account = min(
    cluster_limit / clusters_per_student,
    subnet_group_limit / subnet_groups_per_student,
    ...
)

Example: 50 clusters / 2 per student = 25 students max
```

### 5.4 Lab Approaches Summary (Updated)

| Approach | Description | Tools | Audience |
|----------|-------------|-------|----------|
| **ClickOps** | AWS Console + screenshots | Playwright MCP | Visual learners |
| **CLI** | AWS CLI commands | aws cli, jq | DevOps beginners |
| **SysOps** | Runbooks + operations | Runbooks, scripts | SysOps/Platform |
| **Code** | Python/Node with TODOs | pytest, libraries | Developers |

## 6. Handoff (What's next)

### For PLAN Phase

1. **Update `/knowledge-lab` skill** with:
   - `--approach` argument parsing (clickops, cli, sysops, code)
   - `--tenant-mode` argument (single, multi)
   - Screenshot capture workflow with Playwright
   - Multi-tenant naming convention generation
   - Capacity validation checks
   - Enhanced validation rubric

2. **Create new templates**:
   - `templates/clickops-lab/` - Visual walkthrough + screenshots
   - `templates/cli-lab/` - AWS CLI focused
   - `templates/sysops-lab/` - Runbooks + operations
   - `templates/code-lab/` - Current Python/Node approach

3. **Add Playwright integration**:
   - Screenshot capture command
   - Screenshot validation command
   - Stale screenshot detection
   - UI comparison for consistency

4. **Add multi-tenant support**:
   - Bootstrap with student identification
   - Resource naming convention generator
   - Capacity/limits validation
   - Tagging strategy for resource tracking

5. **Add runbook system**:
   - Runbook template structure
   - Pre-flight checks pattern
   - Progress tracking between runbooks
   - Cleanup runbook generation

### For CODE Phase

- Modify `~/.claude/commands/knowledge-lab.md`
- Create template directories with all variants
- Implement capacity validation logic
- Implement screenshot validation logic
- Create runbook generator

### For COMMIT Phase

- Test with existing ElastiCache labs (RD-01 to RD-10)
- Validate multi-tenant mode with simulated students
- Validate screenshot consistency check works
- Document new features in skill description

### Key Decisions Needed

1. **Screenshot storage**: Git LFS for large images or standard git?
2. **Playwright profile**: Require saved AWS session or prompt for credentials each time?
3. **Validation strictness**: Error on stale screenshots or just warn?
4. **Template location**: Where to store lab templates? (`~/.claude/templates/` or repo-specific?)
5. **Student ID source**: IAM username, email prefix, or manual input?
6. **Capacity thresholds**: At what % of limit should we warn vs block?
7. **Runbook dependencies**: Enforce execution order or allow skip?
8. **Resource cleanup**: Automatic after X hours or manual only?

### New Arguments Summary

```bash
# Approach selection
/knowledge-lab generate MODULE --approach clickops|cli|sysops|code

# Tenant mode
/knowledge-lab generate MODULE --tenant-mode single|multi

# Screenshots
/knowledge-lab screenshots MODULE [--refresh] [--profile PROFILE]
/knowledge-lab validate MODULE --check-screenshots

# Multi-tenant
/knowledge-lab validate MODULE --check-capacity
/knowledge-lab cleanup MODULE --student STUDENT_ID

# Runbooks (sysops approach)
/knowledge-lab runbook MODULE --list
/knowledge-lab runbook MODULE --run 01-setup
/knowledge-lab runbook MODULE --validate
```

### Updated Validation Rubric (100 points)

| Category | Points | Checks |
|----------|--------|--------|
| README Structure | 15 | 5 CLT sections, badge, persona alignment |
| Worked Example / Walkthrough | 12 | Complete, annotated, different from task |
| Starter Code / Runbooks | 12 | Compiles/runs, TODOs/steps clear |
| Tests / Validation | 15 | Coverage >80%, edge cases |
| Hint Chain | 12 | 5 levels, progressive |
| Devcontainer / Bootstrap | 8 | Valid JSON, tools, ports |
| Screenshot Consistency | 10 | Files exist, not stale, match instructions |
| Multi-tenant Support | 10 | Naming convention, capacity checks, tags |
| Facilitator Guide | 6 | Learning objectives, common issues, cleanup |

---

## Git State

- **Commit**: b748fa1 (docs(RD-02): Add AWS Console screenshots for visual walkthrough)
- **Branch**: master
- **Clean**: Yes
