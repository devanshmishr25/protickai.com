-- ============================================================
-- Migration 0016: review step for AI-added do-not-call numbers
-- Mirrors suppressionList in shared/schema.ts.
--
-- A number the AI adds during a call lands as 'pending_review': it blocks
-- calls straight away (the customer was told they would not be called again)
-- but stays in the review queue until a human approves or discards it.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT (IF NOT EXISTS)
-- ============================================================

ALTER TABLE "suppression_list" ADD COLUMN IF NOT EXISTS "status" text DEFAULT 'active' NOT NULL;
ALTER TABLE "suppression_list" ADD COLUMN IF NOT EXISTS "reviewed_at" timestamp;
ALTER TABLE "suppression_list" ADD COLUMN IF NOT EXISTS "reviewed_by" varchar;

-- Numbers already on the list were added before the review step existed; they stay active.
CREATE INDEX IF NOT EXISTS "suppression_list_user_status_idx" ON "suppression_list" ("user_id", "status");
