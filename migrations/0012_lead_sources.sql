-- ============================================================
-- Migration 0012: lead sources
-- integration_accounts, lead_source_mappings, lead_events, and lead-campaign
-- columns on campaigns. Mirrors shared/schema.ts.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "source_type" text DEFAULT 'manual' NOT NULL;
ALTER TABLE "campaigns" ADD COLUMN IF NOT EXISTS "immediate_calling_enabled" boolean DEFAULT true NOT NULL;

CREATE TABLE IF NOT EXISTS "integration_accounts" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "integration_accounts_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "provider" text NOT NULL,
  "name" text NOT NULL,
  "status" text DEFAULT 'connected' NOT NULL,
  "credentials" text,
  "external_account_id" text,
  "webhook_key" text NOT NULL,
  "config" jsonb DEFAULT '{}'::jsonb,
  "poll_cursor" text,
  "last_polled_at" timestamp,
  "last_lead_at" timestamp,
  "last_error" text,
  "last_error_at" timestamp,
  "created_at" timestamp DEFAULT now() NOT NULL,
  "updated_at" timestamp DEFAULT now() NOT NULL
);
CREATE INDEX IF NOT EXISTS "integration_accounts_user_idx" ON "integration_accounts" ("user_id");
CREATE UNIQUE INDEX IF NOT EXISTS "integration_accounts_webhook_key_unique" ON "integration_accounts" ("webhook_key");
CREATE INDEX IF NOT EXISTS "integration_accounts_external_idx" ON "integration_accounts" ("provider", "external_account_id");

CREATE TABLE IF NOT EXISTS "lead_source_mappings" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "lead_source_mappings_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "integration_account_id" varchar NOT NULL CONSTRAINT "lead_source_mappings_integration_account_id_integration_accounts_id_fk" REFERENCES "integration_accounts"("id") ON DELETE CASCADE,
  "source_ref" text NOT NULL,
  "source_name" text,
  "source_parent_ref" text,
  "campaign_id" varchar NOT NULL CONSTRAINT "lead_source_mappings_campaign_id_campaigns_id_fk" REFERENCES "campaigns"("id") ON DELETE CASCADE,
  "agent_id" varchar,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp DEFAULT now() NOT NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS "lead_source_mappings_account_source_unique" ON "lead_source_mappings" ("integration_account_id", "source_ref");
CREATE INDEX IF NOT EXISTS "lead_source_mappings_campaign_idx" ON "lead_source_mappings" ("campaign_id");

CREATE TABLE IF NOT EXISTS "lead_events" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "lead_events_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "integration_account_id" varchar NOT NULL CONSTRAINT "lead_events_integration_account_id_integration_accounts_id_fk" REFERENCES "integration_accounts"("id") ON DELETE CASCADE,
  "provider" text NOT NULL,
  "external_lead_id" text NOT NULL,
  "source_ref" text,
  "source_name" text,
  "status" text DEFAULT 'received' NOT NULL,
  "attempts" integer DEFAULT 0 NOT NULL,
  "next_attempt_at" timestamp DEFAULT now() NOT NULL,
  "locked_at" timestamp,
  "last_error" text,
  "name" text,
  "phone" text,
  "email" text,
  "fields" jsonb,
  "submitted_at" timestamp,
  "ad_campaign_name" text,
  "payload" jsonb,
  "campaign_id" varchar CONSTRAINT "lead_events_campaign_id_campaigns_id_fk" REFERENCES "campaigns"("id") ON DELETE SET NULL,
  "contact_id" varchar CONSTRAINT "lead_events_contact_id_contacts_id_fk" REFERENCES "contacts"("id") ON DELETE SET NULL,
  "call_task_id" varchar,
  "received_at" timestamp DEFAULT now() NOT NULL,
  "processed_at" timestamp
);
CREATE UNIQUE INDEX IF NOT EXISTS "lead_events_account_external_unique" ON "lead_events" ("integration_account_id", "external_lead_id");
CREATE INDEX IF NOT EXISTS "lead_events_status_next_idx" ON "lead_events" ("status", "next_attempt_at");
CREATE INDEX IF NOT EXISTS "lead_events_user_idx" ON "lead_events" ("user_id", "received_at");
CREATE INDEX IF NOT EXISTS "lead_events_campaign_idx" ON "lead_events" ("campaign_id");
