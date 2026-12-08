-- ============================================================
-- Migration 0014: automatic follow-up calls per campaign
-- Off by default: existing campaigns place no new calls until a user turns it on.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "followup_enabled" boolean DEFAULT false NOT NULL;
ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "followup_delay_minutes" integer DEFAULT 1440 NOT NULL;
ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "followup_max_attempts" integer DEFAULT 2 NOT NULL;
