-- ============================================================
-- Migration 0008: call_tasks
--
-- Durable queue of single outbound calls due at a set time (first call to a
-- new ad lead, customer-requested callbacks, their retries). Mirrors
-- callTasks in shared/schema.ts.
--
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT (IF NOT EXISTS)
-- ============================================================

CREATE TABLE IF NOT EXISTS "call_tasks" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "call_tasks_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "campaign_id" varchar CONSTRAINT "call_tasks_campaign_id_campaigns_id_fk" REFERENCES "campaigns"("id") ON DELETE CASCADE,
  "contact_id" varchar CONSTRAINT "call_tasks_contact_id_contacts_id_fk" REFERENCES "contacts"("id") ON DELETE CASCADE,
  "agent_id" varchar NOT NULL,
  "kind" text NOT NULL,
  "priority" integer DEFAULT 0 NOT NULL,
  "status" text DEFAULT 'scheduled' NOT NULL,
  "due_at" timestamp NOT NULL,
  "to_number" text NOT NULL,
  "timezone" text,
  "reason" text,
  "attempts" integer DEFAULT 0 NOT NULL,
  "max_attempts" integer DEFAULT 3 NOT NULL,
  "retry_interval_minutes" integer DEFAULT 30 NOT NULL,
  "last_error" text,
  "locked_at" timestamp,
  "locked_by" text,
  "provider" text,
  "call_id" varchar,
  "provider_call_id" text,
  "calls_row_id" varchar,
  "outcome" text,
  "idempotency_key" text,
  "source_call_id" varchar,
  "metadata" jsonb DEFAULT '{}'::jsonb,
  "created_at" timestamp DEFAULT now() NOT NULL,
  "updated_at" timestamp DEFAULT now() NOT NULL,
  "completed_at" timestamp,
  "cancelled_at" timestamp,
  "cancel_reason" text
);

CREATE INDEX IF NOT EXISTS "call_tasks_status_due_idx" ON "call_tasks" ("status", "due_at");
CREATE INDEX IF NOT EXISTS "call_tasks_contact_idx" ON "call_tasks" ("contact_id");
CREATE INDEX IF NOT EXISTS "call_tasks_campaign_idx" ON "call_tasks" ("campaign_id");
CREATE INDEX IF NOT EXISTS "call_tasks_user_idx" ON "call_tasks" ("user_id");
CREATE UNIQUE INDEX IF NOT EXISTS "call_tasks_idempotency_unique" ON "call_tasks" ("idempotency_key");
CREATE UNIQUE INDEX IF NOT EXISTS "call_tasks_one_open_callback" ON "call_tasks" ("contact_id")
  WHERE kind = 'callback' AND status IN ('scheduled', 'processing');
