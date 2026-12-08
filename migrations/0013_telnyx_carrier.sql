-- ============================================================
-- Migration 0013: Telnyx as a second carrier
-- Telnyx numbers and calls live in the Plivo-family tables with carrier = 'telnyx',
-- so they share the AI pipelines, call history, CRM and campaign features.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

ALTER TABLE "plivo_phone_numbers" ADD COLUMN IF NOT EXISTS "carrier" text DEFAULT 'plivo' NOT NULL;
ALTER TABLE "plivo_calls" ADD COLUMN IF NOT EXISTS "carrier" text DEFAULT 'plivo' NOT NULL;
