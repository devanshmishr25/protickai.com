-- ============================================================
-- Migration 0015: customer_messages
-- WhatsApp and email sends, and documents shared with a customer, for the
-- Customers page. History starts when this is applied.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT
-- ============================================================

CREATE TABLE IF NOT EXISTS "customer_messages" (
  "id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  "user_id" varchar NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "phone" text,
  "email" text,
  "channel" text NOT NULL,
  "title" text NOT NULL,
  "status" text NOT NULL,
  "error" text,
  "url" text,
  "note" text,
  "call_id" varchar,
  "agent_id" varchar,
  "source" text NOT NULL,
  "created_at" timestamp NOT NULL
);

CREATE INDEX IF NOT EXISTS "customer_messages_user_phone_idx" ON "customer_messages" ("user_id", "phone");
CREATE INDEX IF NOT EXISTS "customer_messages_user_email_idx" ON "customer_messages" ("user_id", "email");
