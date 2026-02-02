# Plan: PR-Based Assignment Evaluation System

**Created**: 2026-02-01 | **Effort**: ~12h | **Complexity**: Complex

## 1. Objective

**Goal**: Enable students to submit lab work via Pull Requests with automatic evaluation by a GitHub bot, integrated with the bootcamp-lms evaluation system.

**Why**: Current labs require manual validation. Students need a professional workflow (PR-based) with instant feedback on their submissions, while instructors need automatic grading integration with the LMS.

**Success Criteria**:
1. Students submit work via PR to a designated repo branch
2. GitHub Action evaluates submission against rubric automatically
3. Results sync to bootcamp-lms as `assignment` evaluation type
4. New skill command: `/knowledge assessment create --mode pull-request`

## 2. Decisions Made

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Evaluation trigger | **GitHub Actions** | Native to GitHub, no external bot needed |
| Score sync | **EventBridge** | Existing pattern in bootcamp-lms |
| Event type | **AssignmentSubmitted** | New event, similar to AssessmentCompleted |
| PR validation | **validate.sh + rubric.json** | Reuse existing lab validation |
| Feedback delivery | **PR comment + status check** | Standard GitHub workflow |

## 3. Approach

### Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    PR-BASED ASSIGNMENT EVALUATION FLOW                       │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  STUDENT WORKFLOW                                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐│
│  │ 1. Fork/Clone lab repo                                                  ││
│  │ 2. Complete exercises (following README)                                ││
│  │ 3. Push to branch: submissions/{session_id}                             ││
│  │ 4. Open PR against main                                                 ││
│  └─────────────────────────────────────────────────────────────────────────┘│
│                                    │                                         │
│                                    ▼                                         │
│  GITHUB ACTIONS                                                              │
│  ┌─────────────────────────────────────────────────────────────────────────┐│
│  │ Trigger: PR opened/synchronized to main                                 ││
│  │                                                                         ││
│  │ 1. Checkout code                                                        ││
│  │ 2. Run ./validate.sh (existing lab validation)                          ││
│  │ 3. Parse rubric.json for scoring                                        ││
│  │ 4. Calculate score (0-100)                                              ││
│  │ 5. Post PR comment with feedback                                        ││
│  │ 6. Set commit status (pass/fail)                                        ││
│  │ 7. Emit AssignmentSubmitted event → EventBridge                         ││
│  └─────────────────────────────────────────────────────────────────────────┘│
│                                    │                                         │
│                                    ▼                                         │
│  EVENTBRIDGE → BOOTCAMP-LMS                                                  │
│  ┌─────────────────────────────────────────────────────────────────────────┐│
│  │ Event: AssignmentSubmitted                                              ││
│  │ {                                                                       ││
│  │   "studentId": "cognito-sub or session-id",                             ││
│  │   "assignmentId": "RD-02",                                              ││
│  │   "bootcampId": "elasticache-training-2026",                            ││
│  │   "score": 87,                                                          ││
│  │   "passed": true,                                                       ││
│  │   "prUrl": "https://github.com/...",                                    ││
│  │   "feedback": { ... }                                                   ││
│  │ }                                                                       ││
│  │                                                                         ││
│  │ Lambda: event-assignment-submitted                                      ││
│  │ → Upsert evaluation record (type='assignment')                          ││
│  │ → Keep highest score on conflict                                        ││
│  └─────────────────────────────────────────────────────────────────────────┘│
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Components to Build

1. **GitHub Action Workflow** (`.github/workflows/evaluate-assignment.yml`)
   - Triggers on PR to main from `submissions/*` branches
   - Runs validate.sh, parses rubric, calculates score
   - Posts comment with detailed feedback
   - Emits event to EventBridge

2. **Rubric Schema** (`rubric.json`)
   - Defines criteria, weights, pass threshold
   - Used by validate.sh and GitHub Action

3. **EventBridge Lambda** (`event-assignment-submitted`)
   - New Lambda in bootcamp-lms
   - Processes AssignmentSubmitted events
   - Syncs score to evaluations table

4. **Skill Command** (`/knowledge assessment create --mode pull-request`)
   - Generates all PR-evaluation files for a lab
   - Creates rubric.json from lab validation criteria
   - Adds GitHub Action workflow

## 4. Tasks

### Phase 1: Rubric Schema & Validation (~3h)

1. **Define rubric.json schema** (1h)
   - Criteria array with name, weight, maxPoints
   - Pass threshold (default 70)
   - Feedback templates
   - Deps: None | Risk: Low

2. **Update validate.sh to output JSON** (1h)
   - Add `--json` flag for machine-readable output
   - Output: `{ "criteria": [...], "score": N, "passed": bool }`
   - Deps: Task 1 | Risk: Low

3. **Create rubric.json for RD-02** (1h)
   - Map existing validation checks to rubric criteria
   - Test with validate.sh --json
   - Deps: Tasks 1-2 | Risk: Low

### Phase 2: GitHub Action Workflow (~3h)

4. **Create evaluate-assignment.yml** (2h)
   - Trigger: PR to main from submissions/*
   - Steps: checkout, validate, score, comment, status
   - Use GitHub token for PR comments
   - Deps: Task 2 | Risk: Medium (GitHub API)

5. **Add EventBridge emission** (1h)
   - AWS credentials via GitHub secrets
   - Emit AssignmentSubmitted event
   - Include PR URL, student ID from branch name
   - Deps: Task 4 | Risk: Medium (AWS auth)

### Phase 3: Bootcamp-LMS Integration (~3h)

6. **Create event-assignment-submitted Lambda** (1.5h)
   - Clone event-assessment-completed pattern
   - Handle AssignmentSubmitted event type
   - Map to evaluation_type with type='assignment'
   - Deps: None | Risk: Low

7. **Add EventBridge rule** (0.5h)
   - Pattern: source="bootcamp.labs", detail-type="AssignmentSubmitted"
   - Target: event-assignment-submitted Lambda
   - Deps: Task 6 | Risk: Low

8. **Database migration** (1h)
   - Add pr_url column to evaluations table
   - Add external_pr_id for deduplication
   - Deps: None | Risk: Low

### Phase 4: Skill Integration (~3h)

9. **Add `/knowledge assessment create` command** (2h)
   - Parse `--mode pull-request` flag
   - Generate rubric.json from lab criteria
   - Generate evaluate-assignment.yml
   - Update lab README with submission instructions
   - Deps: Tasks 1-4 | Risk: Low

10. **Add submission instructions to README template** (1h)
    - Fork/clone instructions
    - Branch naming: `submissions/{session_id}`
    - PR creation guide
    - Deps: Task 9 | Risk: Low

**Total**: ~12h

## 5. Quality Strategy

### Tests

- **Unit**: rubric.json schema validation
- **Integration**: validate.sh --json output parsing
- **E2E**: Submit test PR, verify score in LMS

### Validation Checklist

- [ ] validate.sh outputs valid JSON with --json flag
- [ ] GitHub Action runs on PR and posts comment
- [ ] Score appears in bootcamp-lms evaluations
- [ ] Student sees submission status in LMS dashboard
- [ ] `/knowledge assessment create` generates all files

## 6. Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| AWS credentials in GitHub | High | Use OIDC federation, not long-lived keys |
| Student ID mapping | Medium | Use session_id from branch name + enrollment lookup |
| Rate limiting on PRs | Low | Debounce rapid pushes, use workflow_run |
| validate.sh fails on runner | Medium | Use same docker image as Codespaces |

### Assumptions

- Labs have validate.sh that can be extended
- Students have GitHub accounts
- bootcamp-lms can receive events from GitHub Actions
- Session IDs are unique and trackable

### Out of Scope (Phase 2)

- Code review by instructors (manual process)
- Plagiarism detection
- Group assignments
- Retry limits

## 7. File Changes Summary

### New Files (Lab Template)

```
labs/{MODULE}/
├── .github/
│   └── workflows/
│       └── evaluate-assignment.yml   # GitHub Action for PR evaluation
├── rubric.json                       # Scoring criteria
└── SUBMISSION.md                     # How to submit via PR
```

### New Files (bootcamp-lms)

```
bootcamp-lms/
├── backend/src/functions/
│   └── event-assignment-submitted/
│       ├── index.ts                  # EventBridge consumer
│       └── index.test.ts             # Unit tests
├── backend/migrations/
│   └── 0XX_pr_evaluation.sql         # Add pr_url column
└── terraform/
    └── eventbridge-assignment.tf     # EventBridge rule
```

### Modified Files

```
~/.claude/commands/knowledge-lab.md
├── Add `assessment create` action
├── Add `--mode pull-request` flag
├── Add rubric.json generation logic
└── Add evaluate-assignment.yml template
```

---

## Skill Command: `/knowledge assessment create --mode pull-request`

### Usage

```bash
/knowledge assessment create --mode pull-request [OPTIONS]
```

### Description

Generates all necessary files for PR-based automatic evaluation of a lab assignment. This command reads the existing lab structure (validate.sh, README.md) and creates the GitHub Action workflow, rubric schema, and submission instructions.

### Options

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--mode` | Yes | - | Evaluation mode: `pull-request` for PR-based auto-grading |
| `--lab-path` | No | Current directory | Path to the lab module (e.g., `labs/redis/RD-02`) |
| `--bootcamp-id` | No | From lab config | Course/cohort identifier for LMS integration |
| `--pass-threshold` | No | `70` | Minimum score (0-100) to pass |
| `--aws-region` | No | `us-east-1` | AWS region for EventBridge events |

### Example

```bash
# From lab directory
cd labs/redis/RD-02
/knowledge assessment create --mode pull-request --pass-threshold 75

# With explicit path
/knowledge assessment create --mode pull-request --lab-path labs/redis/RD-02 --bootcamp-id elasticache-2026
```

### Generated Files

```
labs/{MODULE}/
├── .github/
│   └── workflows/
│       └── evaluate-assignment.yml   # GitHub Action workflow
├── rubric.json                       # Scoring criteria (auto-generated from validate.sh)
└── SUBMISSION.md                     # Student submission instructions
```

### How It Works

1. **Reads existing lab structure**:
   - Parses `validate.sh` to extract validation criteria
   - Reads `README.md` for module metadata
   - Gets lab configuration from `.lab-config` if present

2. **Generates rubric.json**:
   - Maps validation checks to scoring criteria
   - Assigns weights based on complexity
   - Sets pass threshold

3. **Creates GitHub Action workflow**:
   - Triggers on PR to `main` from `submissions/*` branches
   - Runs validation, calculates score, posts feedback
   - Emits `AssignmentSubmitted` event to EventBridge

4. **Creates SUBMISSION.md**:
   - Fork/clone instructions
   - Branch naming convention: `submissions/{session_id}`
   - PR creation guide with screenshots

### Integration with LMS

When a student opens a PR:

```
Student PR → GitHub Action → validate.sh → rubric.json → Score
                                                            ↓
                                              EventBridge → bootcamp-lms
                                                            ↓
                                              evaluations table (type='assignment')
```

The score is automatically synced to bootcamp-lms and appears in the student's dashboard.

---

## Event Schema

### AssignmentSubmitted Event

```typescript
interface AssignmentSubmittedEvent {
  source: 'bootcamp.labs';
  'detail-type': 'AssignmentSubmitted';
  detail: {
    attemptId: string;          // Unique submission ID (PR number + timestamp)
    studentId: string;          // Session ID from branch name
    assignmentId: string;       // Module ID (e.g., "RD-02")
    bootcampId: string;         // Course/cohort identifier
    score: number;              // 0-100
    passed: boolean;            // score >= threshold
    prUrl: string;              // GitHub PR URL
    prNumber: number;           // PR number for reference
    feedback: {
      criteria: Array<{
        name: string;
        passed: boolean;
        points: number;
        maxPoints: number;
        message: string;
      }>;
      summary: string;
    };
    submittedAt: string;        // ISO timestamp
  };
}
```

---

## Rubric Schema

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "properties": {
    "moduleId": { "type": "string" },
    "moduleName": { "type": "string" },
    "passThreshold": { "type": "number", "default": 70 },
    "criteria": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "id": { "type": "string" },
          "name": { "type": "string" },
          "description": { "type": "string" },
          "weight": { "type": "number" },
          "maxPoints": { "type": "number" },
          "validationCommand": { "type": "string" },
          "successPattern": { "type": "string" }
        },
        "required": ["id", "name", "weight", "maxPoints"]
      }
    }
  },
  "required": ["moduleId", "criteria"]
}
```

---

## GitHub Action Template

```yaml
name: Evaluate Assignment

on:
  pull_request:
    branches: [main]
    paths-ignore:
      - '**.md'
      - '.github/**'

jobs:
  evaluate:
    if: startsWith(github.head_ref, 'submissions/')
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Extract student ID
        id: student
        run: |
          BRANCH="${{ github.head_ref }}"
          STUDENT_ID="${BRANCH#submissions/}"
          echo "student_id=$STUDENT_ID" >> $GITHUB_OUTPUT

      - name: Run validation
        id: validate
        run: |
          chmod +x ./validate.sh
          ./validate.sh --json > validation-result.json
          cat validation-result.json

      - name: Calculate score
        id: score
        run: |
          SCORE=$(jq '.score' validation-result.json)
          PASSED=$(jq '.passed' validation-result.json)
          echo "score=$SCORE" >> $GITHUB_OUTPUT
          echo "passed=$PASSED" >> $GITHUB_OUTPUT

      - name: Post PR comment
        uses: actions/github-script@v7
        with:
          script: |
            const result = require('./validation-result.json');
            const body = `## Assignment Evaluation Results

            **Score**: ${result.score}/100 ${result.passed ? '✅ PASSED' : '❌ NEEDS WORK'}

            ### Criteria Breakdown
            ${result.criteria.map(c =>
              `- ${c.passed ? '✅' : '❌'} ${c.name}: ${c.points}/${c.maxPoints}`
            ).join('\n')}

            ${result.feedback || ''}
            `;

            github.rest.issues.createComment({
              owner: context.repo.owner,
              repo: context.repo.repo,
              issue_number: context.issue.number,
              body
            });

      - name: Emit to EventBridge
        if: always()
        run: |
          aws events put-events --entries '[{
            "Source": "bootcamp.labs",
            "DetailType": "AssignmentSubmitted",
            "Detail": "{...}"
          }]'
        env:
          AWS_REGION: us-east-1
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
```

---

## Next Steps

1. **Review this plan** - Any concerns about the architecture?
2. **Approve** - Ready to proceed with implementation?
3. **Decision needed**: Should the bootcamp-lms Lambda be created in this phase or separate?

**Recommended implementation order**: Phase 1 → Phase 2 → Phase 4 → Phase 3 (LMS integration last)
