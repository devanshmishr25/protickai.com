-- ============================================================
-- Migration 0011: call outcomes
-- calls.outcome (per attempt) and contacts.last_outcome / last_outcome_at.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

ALTER TABLE "calls" ADD COLUMN IF NOT EXISTS "outcome" text;
ALTER TABLE "contacts" ADD COLUMN IF NOT EXISTS "last_outcome" text;
ALTER TABLE "contacts" ADD COLUMN IF NOT EXISTS "last_outcome_at" timestamp;
