-- ============================================================
-- Migration 0009: suppression_list (do-not-call numbers per account)
-- Mirrors suppressionList in shared/schema.ts.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT (IF NOT EXISTS)
-- ============================================================

CREATE TABLE IF NOT EXISTS "suppression_list" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "suppression_list_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "phone" text NOT NULL,
  "reason" text DEFAULT 'manual' NOT NULL,
  "source" text DEFAULT 'dashboard' NOT NULL,
  "note" text,
  "source_call_id" varchar,
  "created_by" varchar,
  "created_at" timestamp DEFAULT now() NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS "suppression_list_user_phone_unique" ON "suppression_list" ("user_id", "phone");
