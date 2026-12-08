ALTER TABLE "users" ADD COLUMN "subscription_duration" text DEFAULT 'monthly';--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN "subscription_expiry_date" date;