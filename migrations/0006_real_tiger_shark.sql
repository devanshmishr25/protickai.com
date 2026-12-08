CREATE TABLE "flow_test_queue" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" varchar NOT NULL,
	"flow_id" varchar NOT NULL,
	"to_phone" text NOT NULL,
	"status" text DEFAULT 'waiting' NOT NULL,
	"call_id" varchar,
	"error_message" text,
	"processed_at" timestamp,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "google_calendar_credentials" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" varchar NOT NULL,
	"access_token" text NOT NULL,
	"refresh_token" text NOT NULL,
	"token_expiry" timestamp NOT NULL,
	"connected_email" text NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "google_calendar_credentials_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "google_sheets_credentials" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" varchar NOT NULL,
	"access_token" text NOT NULL,
	"refresh_token" text NOT NULL,
	"token_expiry" timestamp NOT NULL,
	"connected_email" text NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "google_sheets_credentials_user_id_unique" UNIQUE("user_id")
);
--> statement-breakpoint
CREATE TABLE "phone_release_retry_queue" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"phone_number_id" varchar NOT NULL,
	"provider" text NOT NULL,
	"provider_sid" text NOT NULL,
	"user_id" varchar,
	"attempts" integer DEFAULT 0 NOT NULL,
	"last_error" text,
	"next_retry_at" timestamp DEFAULT now() NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "user_feedback" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" varchar NOT NULL,
	"type" text NOT NULL,
	"subject" text NOT NULL,
	"description" text NOT NULL,
	"status" text DEFAULT 'open' NOT NULL,
	"priority" text DEFAULT 'medium',
	"admin_response" text,
	"responded_by" varchar,
	"responded_at" timestamp,
	"page_url" text,
	"user_agent" text,
	"screenshot" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
ALTER TABLE "fonoster_credentials" DISABLE ROW LEVEL SECURITY;--> statement-breakpoint
DROP TABLE "fonoster_credentials" CASCADE;--> statement-breakpoint
ALTER TABLE "sip_calls" DROP CONSTRAINT "sip_calls_sip_phone_number_id_sip_phone_numbers_id_fk";
--> statement-breakpoint
ALTER TABLE "sip_calls" DROP CONSTRAINT "sip_calls_agent_id_agents_id_fk";
--> statement-breakpoint
ALTER TABLE "sip_trunks" DROP CONSTRAINT "sip_trunks_fonoster_credential_id_fonoster_credentials_id_fk";
--> statement-breakpoint
ALTER TABLE "agents" ALTER COLUMN "voice_stability" SET DEFAULT 0.65;--> statement-breakpoint
ALTER TABLE "agents" ALTER COLUMN "voice_speed" SET DEFAULT 0.92;--> statement-breakpoint
ALTER TABLE "plivo_calls" ALTER COLUMN "openai_model" SET DEFAULT 'gpt-realtime-1.5';--> statement-breakpoint
ALTER TABLE "seo_settings" ALTER COLUMN "robots_rules" SET DEFAULT '[{"userAgent":"*","allow":["/","/pricing","/features","/use-cases","/integrations","/blog","/contact","/about","/privacy","/terms"],"disallow":["/app/","/admin/","/api/"]}]'::jsonb;--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "sip_phone_number_id" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "direction" SET DATA TYPE varchar(20);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "engine" SET DATA TYPE varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "to_number" SET DATA TYPE varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "from_number" SET DATA TYPE varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "external_call_id" SET DATA TYPE varchar(255);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "status" SET DATA TYPE varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "status" SET DEFAULT 'initiated';--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "status" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "duration_seconds" SET DEFAULT 0;--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "created_at" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "sip_calls" ALTER COLUMN "updated_at" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "twilio_openai_calls" ALTER COLUMN "openai_model" SET DEFAULT 'gpt-realtime-1.5';--> statement-breakpoint
ALTER TABLE "users" ALTER COLUMN "created_at" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "users" ALTER COLUMN "updated_at" DROP NOT NULL;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "messaging_email_enabled" boolean DEFAULT false;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "messaging_whatsapp_enabled" boolean DEFAULT false;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "messaging_email_template" text;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "messaging_whatsapp_template" text;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "messaging_whatsapp_variables" text;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "expressive_mode" boolean DEFAULT false;--> statement-breakpoint
ALTER TABLE "agents" ADD COLUMN "turn_timeout" double precision DEFAULT 1.5;--> statement-breakpoint
ALTER TABLE "appointment_settings" ADD COLUMN "sync_to_google_calendar" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "appointments" ADD COLUMN "status_reason" varchar(500);--> statement-breakpoint
ALTER TABLE "appointments" ADD COLUMN "google_calendar_event_id" varchar(255);--> statement-breakpoint
ALTER TABLE "calls" ADD COLUMN "agent_id" varchar;--> statement-breakpoint
ALTER TABLE "calls" ADD COLUMN "engine_type" text;--> statement-breakpoint
ALTER TABLE "calls" ADD COLUMN "credits_used" integer DEFAULT 0;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "retry_max_attempts" integer DEFAULT 3;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "retry_interval_minutes" integer DEFAULT 60;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "retry_on_no_answer" boolean DEFAULT true;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "retry_on_busy" boolean DEFAULT false;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "retry_on_failed" boolean DEFAULT false;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "batch_job_history" jsonb DEFAULT '[]'::jsonb;--> statement-breakpoint
ALTER TABLE "campaigns" ADD COLUMN "current_retry_pass" integer DEFAULT 0;--> statement-breakpoint
ALTER TABLE "contacts" ADD COLUMN "attempt_count" integer DEFAULT 1;--> statement-breakpoint
ALTER TABLE "contacts" ADD COLUMN "last_attempt_at" timestamp;--> statement-breakpoint
ALTER TABLE "contacts" ADD COLUMN "next_retry_at" timestamp;--> statement-breakpoint
ALTER TABLE "phone_numbers" ADD COLUMN "credentials_synced_at" timestamp;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "sip_trunk_id" varchar;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "openai_call_id" varchar(255);--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "elevenlabs_conversation_id" varchar(255);--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "credits_used" numeric(10, 2) DEFAULT '0';--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "recording_url" text;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "transcript" jsonb;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "ai_summary" text;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "sentiment" varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "classification" varchar(50);--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "sip_headers" jsonb;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "metadata" jsonb;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD COLUMN "answered_at" timestamp;--> statement-breakpoint
ALTER TABLE "sip_phone_numbers" ADD COLUMN "eleven_labs_credential_id" varchar;--> statement-breakpoint
ALTER TABLE "sip_phone_numbers" ADD COLUMN "credentials_synced_at" timestamp;--> statement-breakpoint
ALTER TABLE "flow_test_queue" ADD CONSTRAINT "flow_test_queue_flow_id_flows_id_fk" FOREIGN KEY ("flow_id") REFERENCES "public"."flows"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_feedback" ADD CONSTRAINT "user_feedback_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_feedback" ADD CONSTRAINT "user_feedback_responded_by_users_id_fk" FOREIGN KEY ("responded_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "phone_release_retry_queue_next_retry_at_idx" ON "phone_release_retry_queue" USING btree ("next_retry_at");--> statement-breakpoint
CREATE INDEX "phone_release_retry_queue_phone_number_id_idx" ON "phone_release_retry_queue" USING btree ("phone_number_id");--> statement-breakpoint
ALTER TABLE "sip_calls" ADD CONSTRAINT "sip_calls_sip_trunk_id_sip_trunks_id_fk" FOREIGN KEY ("sip_trunk_id") REFERENCES "public"."sip_trunks"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD CONSTRAINT "sip_calls_sip_phone_number_id_sip_phone_numbers_id_fk" FOREIGN KEY ("sip_phone_number_id") REFERENCES "public"."sip_phone_numbers"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sip_calls" ADD CONSTRAINT "sip_calls_agent_id_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."agents"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sip_phone_numbers" ADD CONSTRAINT "sip_phone_numbers_eleven_labs_credential_id_eleven_labs_credentials_id_fk" FOREIGN KEY ("eleven_labs_credential_id") REFERENCES "public"."eleven_labs_credentials"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "calls_user_id_idx" ON "calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "calls_campaign_id_idx" ON "calls" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "calls_contact_id_idx" ON "calls" USING btree ("contact_id");--> statement-breakpoint
CREATE INDEX "calls_status_idx" ON "calls" USING btree ("status");--> statement-breakpoint
CREATE INDEX "calls_created_at_idx" ON "calls" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "calls_twilio_sid_idx" ON "calls" USING btree ("twilio_sid");--> statement-breakpoint
CREATE INDEX "calls_elevenlabs_conversation_id_idx" ON "calls" USING btree ("elevenlabs_conversation_id");--> statement-breakpoint
CREATE INDEX "calls_agent_id_idx" ON "calls" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "campaigns_user_id_idx" ON "campaigns" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "campaigns_status_idx" ON "campaigns" USING btree ("status");--> statement-breakpoint
CREATE INDEX "campaigns_deleted_at_idx" ON "campaigns" USING btree ("deleted_at");--> statement-breakpoint
CREATE INDEX "campaigns_agent_id_idx" ON "campaigns" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "contacts_campaign_id_idx" ON "contacts" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "contacts_status_idx" ON "contacts" USING btree ("status");--> statement-breakpoint
CREATE UNIQUE INDEX "credit_transactions_user_reference_unique" ON "credit_transactions" USING btree ("user_id","reference") WHERE reference IS NOT NULL;--> statement-breakpoint
CREATE INDEX "credit_transactions_user_id_idx" ON "credit_transactions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "credit_transactions_created_at_idx" ON "credit_transactions" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "agents_user_id_idx" ON "incoming_agents" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "agents_credential_id_idx" ON "incoming_agents" USING btree ("eleven_labs_credential_id");--> statement-breakpoint
CREATE INDEX "agents_eleven_labs_agent_id_idx" ON "incoming_agents" USING btree ("eleven_labs_agent_id");--> statement-breakpoint
CREATE INDEX "phone_numbers_user_id_idx" ON "phone_numbers" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "phone_numbers_status_idx" ON "phone_numbers" USING btree ("status");--> statement-breakpoint
CREATE INDEX "phone_numbers_next_billing_date_idx" ON "phone_numbers" USING btree ("next_billing_date");--> statement-breakpoint
CREATE INDEX "plivo_calls_user_id_idx" ON "plivo_calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "plivo_calls_campaign_id_idx" ON "plivo_calls" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "plivo_calls_contact_id_idx" ON "plivo_calls" USING btree ("contact_id");--> statement-breakpoint
CREATE INDEX "plivo_calls_status_idx" ON "plivo_calls" USING btree ("status");--> statement-breakpoint
CREATE INDEX "plivo_calls_created_at_idx" ON "plivo_calls" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "plivo_calls_plivo_call_uuid_idx" ON "plivo_calls" USING btree ("plivo_call_uuid");--> statement-breakpoint
CREATE INDEX "refresh_tokens_user_id_idx" ON "refresh_tokens" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "refresh_tokens_expires_at_idx" ON "refresh_tokens" USING btree ("expires_at");--> statement-breakpoint
CREATE INDEX "sip_calls_user_id_idx" ON "sip_calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "sip_calls_campaign_id_idx" ON "sip_calls" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "sip_calls_contact_id_idx" ON "sip_calls" USING btree ("contact_id");--> statement-breakpoint
CREATE INDEX "sip_calls_status_idx" ON "sip_calls" USING btree ("status");--> statement-breakpoint
CREATE INDEX "sip_calls_created_at_idx" ON "sip_calls" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "sip_calls_external_call_id_idx" ON "sip_calls" USING btree ("external_call_id");--> statement-breakpoint
CREATE INDEX "sip_calls_elevenlabs_conversation_id_idx" ON "sip_calls" USING btree ("elevenlabs_conversation_id");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_user_id_idx" ON "twilio_openai_calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_campaign_id_idx" ON "twilio_openai_calls" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_contact_id_idx" ON "twilio_openai_calls" USING btree ("contact_id");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_status_idx" ON "twilio_openai_calls" USING btree ("status");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_created_at_idx" ON "twilio_openai_calls" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "twilio_openai_calls_twilio_call_sid_idx" ON "twilio_openai_calls" USING btree ("twilio_call_sid");--> statement-breakpoint
ALTER TABLE "sip_calls" DROP COLUMN "transcript_json";--> statement-breakpoint
ALTER TABLE "sip_calls" DROP COLUMN "conversation_data";--> statement-breakpoint
ALTER TABLE "sip_phone_numbers" DROP COLUMN "external_fonoster_phone_id";--> statement-breakpoint
ALTER TABLE "sip_trunks" DROP COLUMN "external_fonoster_trunk_id";--> statement-breakpoint
ALTER TABLE "sip_trunks" DROP COLUMN "fonoster_credential_id";