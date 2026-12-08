-- ============================================================
-- Migration 0010: campaigns.callbacks_enabled
-- Lets the AI agent schedule customer-requested callbacks for a campaign.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "callbacks_enabled" boolean DEFAULT true NOT NULL;
