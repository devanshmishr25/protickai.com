-- ============================================================
-- Migration 0017: consent_records (consent captured off the platform)
-- Mirrors consentRecords in shared/schema.ts.
--
-- Customers reached from an uploaded list have no opt-in the product can
-- point at, so the consent card read "Not recorded" with nothing the user
-- could do about it. A person can now record the consent they hold:
-- said on a call, signed on paper, taken on the company's own web form.
-- Opt-outs are not kept here; those go on the do-not-call list.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT (IF NOT EXISTS)
-- ============================================================

CREATE TABLE IF NOT EXISTS "consent_records" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL CONSTRAINT "consent_records_user_id_users_id_fk" REFERENCES "users"("id") ON DELETE CASCADE,
  "phone" text,
  "email" text,
  "captured_via" text NOT NULL,
  "captured_at" timestamp NOT NULL,
  "note" text,
  "source_call_id" varchar,
  "recorded_by" varchar,
  "created_at" timestamp DEFAULT now() NOT NULL
);

CREATE INDEX IF NOT EXISTS "consent_records_user_phone_idx" ON "consent_records" ("user_id", "phone");
CREATE INDEX IF NOT EXISTS "consent_records_user_email_idx" ON "consent_records" ("user_id", "email");
