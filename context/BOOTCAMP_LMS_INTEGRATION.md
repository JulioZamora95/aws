# Bootcamp-LMS Integration: PR-Based Assignment Evaluation

**Context for**: `~/bootcamp-dev/bootcamp-lms`
**Source**: `aws-mc-gs/labs` PR evaluation system
**Date**: 2026-02-01

## Overview

This document provides all context needed to implement Phase 3 of the PR-Based Assignment Evaluation system in the bootcamp-lms project.

## What Already Exists

### In `aws-mc-gs/labs`

1. **validate.sh with --json output** - Labs can output machine-readable validation results
2. **GitHub Action workflow** - Triggers on PR, runs validation, emits EventBridge event
3. **rubric.json** - Scoring criteria per lab module

### Event Flow

```
GitHub PR → GitHub Action → validate.sh --json → EventBridge → bootcamp-lms Lambda
                                                      ↓
                                               evaluations table
```

## What Needs to Be Built in bootcamp-lms

### 1. Lambda Function: `event-assignment-submitted`

**Location**: `backend/src/functions/event-assignment-submitted/`

**Purpose**: Process `AssignmentSubmitted` events from GitHub Actions and record scores in the evaluations table.

**Pattern to follow**: Clone `event-assessment-completed` Lambda structure.

```typescript
// backend/src/functions/event-assignment-submitted/index.ts

import { EventBridgeHandler } from 'aws-lambda';
import { db } from '@/lib/db';

interface AssignmentSubmittedDetail {
  attemptId: string;          // Unique: PR number + timestamp
  studentId: string;          // Session ID from branch name
  assignmentId: string;       // Module ID (e.g., "RD-02")
  bootcampId: string;         // Course/cohort identifier
  score: number;              // 0-100
  passed: boolean;            // score >= threshold
  prUrl: string;              // GitHub PR URL
  prNumber: number;           // PR number
  submittedAt: string;        // ISO timestamp
}

export const handler: EventBridgeHandler<'AssignmentSubmitted', AssignmentSubmittedDetail> = async (event) => {
  const detail = event.detail;

  console.log('Processing AssignmentSubmitted event:', {
    studentId: detail.studentId,
    assignmentId: detail.assignmentId,
    score: detail.score,
  });

  try {
    // 1. Find enrollment by studentId + bootcampId
    const enrollment = await db.enrollment.findFirst({
      where: {
        // studentId could be session_id or cognito_sub depending on setup
        // May need lookup table: session_id → user_id
        bootcamp: { externalId: detail.bootcampId },
        OR: [
          { user: { externalId: detail.studentId } },
          { sessionId: detail.studentId },
        ],
      },
    });

    if (!enrollment) {
      console.warn('Enrollment not found for student:', detail.studentId);
      // Could create pending record for manual review
      return;
    }

    // 2. Find or create evaluation_type for this assignment
    const evaluationType = await db.evaluationType.upsert({
      where: {
        bootcampId_externalId: {
          bootcampId: enrollment.bootcampId,
          externalId: detail.assignmentId,
        },
      },
      create: {
        bootcampId: enrollment.bootcampId,
        externalId: detail.assignmentId,
        name: `Lab Assignment: ${detail.assignmentId}`,
        type: 'assignment',
        weight: 1.0,
        passingScore: 70,
      },
      update: {},
    });

    // 3. Upsert evaluation (keep highest score)
    const existingEvaluation = await db.evaluation.findFirst({
      where: {
        enrollmentId: enrollment.id,
        evaluationTypeId: evaluationType.id,
      },
    });

    if (existingEvaluation && existingEvaluation.score >= detail.score) {
      console.log('Keeping existing higher score:', existingEvaluation.score);
      return;
    }

    await db.evaluation.upsert({
      where: {
        enrollmentId_evaluationTypeId: {
          enrollmentId: enrollment.id,
          evaluationTypeId: evaluationType.id,
        },
      },
      create: {
        enrollmentId: enrollment.id,
        evaluationTypeId: evaluationType.id,
        score: detail.score,
        passed: detail.passed,
        attemptId: detail.attemptId,
        prUrl: detail.prUrl,
        submittedAt: new Date(detail.submittedAt),
      },
      update: {
        score: detail.score,
        passed: detail.passed,
        attemptId: detail.attemptId,
        prUrl: detail.prUrl,
        submittedAt: new Date(detail.submittedAt),
        updatedAt: new Date(),
      },
    });

    console.log('Evaluation recorded successfully');
  } catch (error) {
    console.error('Failed to process AssignmentSubmitted event:', error);
    throw error; // Let EventBridge handle retry
  }
};
```

### 2. EventBridge Rule

**Location**: `terraform/eventbridge-assignment.tf`

```hcl
# EventBridge rule for AssignmentSubmitted events from GitHub Actions

resource "aws_cloudwatch_event_rule" "assignment_submitted" {
  name        = "${var.environment}-assignment-submitted"
  description = "Capture AssignmentSubmitted events from lab GitHub Actions"

  event_pattern = jsonencode({
    source      = ["bootcamp.labs"]
    detail-type = ["AssignmentSubmitted"]
  })

  tags = var.common_tags
}

resource "aws_cloudwatch_event_target" "assignment_submitted_lambda" {
  rule      = aws_cloudwatch_event_rule.assignment_submitted.name
  target_id = "event-assignment-submitted"
  arn       = aws_lambda_function.event_assignment_submitted.arn
}

resource "aws_lambda_permission" "allow_eventbridge_assignment" {
  statement_id  = "AllowEventBridgeAssignment"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.event_assignment_submitted.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.assignment_submitted.arn
}
```

### 3. Database Migration

**Location**: `backend/migrations/0XX_pr_evaluation.sql`

```sql
-- Add PR-specific columns to evaluations table

ALTER TABLE evaluations
ADD COLUMN IF NOT EXISTS pr_url VARCHAR(500),
ADD COLUMN IF NOT EXISTS attempt_id VARCHAR(100);

-- Index for deduplication
CREATE INDEX IF NOT EXISTS idx_evaluations_attempt_id
ON evaluations(attempt_id);

-- Optional: Add session_id to enrollments for session-based student lookup
ALTER TABLE enrollments
ADD COLUMN IF NOT EXISTS session_id VARCHAR(50);

CREATE INDEX IF NOT EXISTS idx_enrollments_session_id
ON enrollments(session_id);

-- Comment for clarity
COMMENT ON COLUMN evaluations.pr_url IS 'GitHub PR URL for assignment submissions';
COMMENT ON COLUMN evaluations.attempt_id IS 'Unique attempt ID: PR_NUMBER-TIMESTAMP';
COMMENT ON COLUMN enrollments.session_id IS 'Session ID for shared IAM model labs';
```

### 4. Prisma Schema Update

**Location**: `backend/prisma/schema.prisma`

```prisma
model Evaluation {
  id               String   @id @default(cuid())
  enrollmentId     String
  evaluationTypeId String
  score            Float
  passed           Boolean
  attemptId        String?  // PR number + timestamp
  prUrl            String?  // GitHub PR URL
  submittedAt      DateTime?
  createdAt        DateTime @default(now())
  updatedAt        DateTime @updatedAt

  enrollment     Enrollment     @relation(fields: [enrollmentId], references: [id])
  evaluationType EvaluationType @relation(fields: [evaluationTypeId], references: [id])

  @@unique([enrollmentId, evaluationTypeId])
  @@index([attemptId])
}

model Enrollment {
  id         String   @id @default(cuid())
  userId     String
  bootcampId String
  sessionId  String?  // For shared IAM model
  // ... existing fields

  @@index([sessionId])
}
```

## Event Schema Reference

### AssignmentSubmitted Event

```typescript
interface AssignmentSubmittedEvent {
  source: 'bootcamp.labs';
  'detail-type': 'AssignmentSubmitted';
  detail: {
    attemptId: string;          // "123-1706812800" (PR# + unix timestamp)
    studentId: string;          // "alice01" (from branch submissions/alice01)
    assignmentId: string;       // "RD-02" (lab module ID)
    bootcampId: string;         // "elasticache-training-2026"
    score: number;              // 0-100
    passed: boolean;            // score >= passThreshold
    prUrl: string;              // "https://github.com/org/repo/pull/123"
    prNumber: number;           // 123
    feedback?: {
      criteria: Array<{
        name: string;
        passed: boolean;
        points: number;
        maxPoints: number;
        message: string;
      }>;
      summary: string;
    };
    submittedAt: string;        // "2026-02-01T16:00:00Z"
  };
}
```

## Student ID Mapping

The `studentId` in events comes from the Git branch name (`submissions/{studentId}`). This needs to be mapped to a user in bootcamp-lms.

### Options

1. **Session ID in Enrollment**: Add `session_id` column to enrollments table. Instructor assigns session IDs that match branch names.

2. **Lookup Table**: Create `student_sessions` table mapping session_id → user_id.

3. **User External ID**: Use user's external_id (Cognito sub) as branch name.

**Recommended**: Option 1 (session_id in enrollment) for simplicity with shared IAM model.

## Testing

### Manual Event Test

```bash
# Emit test event to EventBridge
aws events put-events --entries '[{
  "Source": "bootcamp.labs",
  "DetailType": "AssignmentSubmitted",
  "Detail": "{\"attemptId\":\"TEST-001\",\"studentId\":\"testuser\",\"assignmentId\":\"RD-02\",\"bootcampId\":\"elasticache-training\",\"score\":85,\"passed\":true,\"prUrl\":\"https://github.com/test/repo/pull/1\",\"prNumber\":1,\"submittedAt\":\"2026-02-01T12:00:00Z\"}"
}]'
```

### Verify in Database

```sql
SELECT e.*, et.name as evaluation_type_name
FROM evaluations e
JOIN evaluation_types et ON e.evaluation_type_id = et.id
WHERE et.type = 'assignment'
ORDER BY e.created_at DESC;
```

## Implementation Checklist

- [ ] Create `event-assignment-submitted` Lambda function
- [ ] Add Lambda to serverless.yml or terraform
- [ ] Create EventBridge rule in terraform
- [ ] Run database migration for pr_url, attempt_id columns
- [ ] Update Prisma schema
- [ ] Add session_id to enrollments (if using shared IAM model)
- [ ] Create tests for Lambda
- [ ] Deploy to staging
- [ ] Test with real PR submission
- [ ] Deploy to production

## Related Files in aws-mc-gs/labs

```
labs/
├── EPCC_PLAN.md                              # Full architecture plan
├── redis/RD-02/
│   ├── validate.sh                           # --json flag for machine output
│   ├── rubric.json                           # Scoring criteria
│   ├── SUBMISSION.md                         # Student instructions
│   └── .github/workflows/
│       └── evaluate-assignment.yml           # GitHub Action that emits events
└── context/
    └── BOOTCAMP_LMS_INTEGRATION.md           # This file
```

## Questions for bootcamp-lms Implementation

1. **Student ID mapping strategy**: Which option to use?
2. **Error handling**: Create pending records for unknown students, or drop?
3. **Notifications**: Should students get email when score is recorded?
4. **Dashboard**: Show PR link in student evaluation details?

---

*Generated for handoff to bootcamp-lms project*
