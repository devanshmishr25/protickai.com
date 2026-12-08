-- ============================================================
-- Migration 0018: several WhatsApp templates per agent
-- Mirrors agents.messagingWhatsappTemplates in shared/schema.ts.
--
-- messaging_whatsapp_template stays the default template (and the one whose
-- variables are mapped). This column lists the others the agent may choose
-- from when the caller asks for something else, such as a location pin or an
-- invoice.
-- SAFE TO RUN ON EXISTING DATABASES / IDEMPOTENT (IF NOT EXISTS)
-- ============================================================

ALTER TABLE "agents" ADD COLUMN IF NOT EXISTS "messaging_whatsapp_templates" text[];
