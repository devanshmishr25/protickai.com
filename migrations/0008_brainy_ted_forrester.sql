ALTER TABLE "plans" ADD COLUMN "voice_openai_enabled" boolean DEFAULT true NOT NULL;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "voice_elevenlabs_enabled" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "voice_custom_enabled" boolean DEFAULT false NOT NULL;