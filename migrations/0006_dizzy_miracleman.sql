ALTER TABLE "campaigns" DROP CONSTRAINT "campaigns_agent_id_agents_id_fk";
--> statement-breakpoint
ALTER TABLE "campaigns" ALTER COLUMN "type" SET DEFAULT 'outbound';--> statement-breakpoint
ALTER TABLE "leads" ADD COLUMN "sip_call_id" varchar;--> statement-breakpoint
ALTER TABLE "leads" ADD COLUMN "ve_session_id" varchar;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "quarterly_price" numeric(10, 2);--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "razorpay_quarterly_price" numeric(10, 2);--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "stripe_quarterly_price_id" text;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "razorpay_quarterly_plan_id" text;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "paypal_quarterly_price" numeric(10, 2);--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "paypal_quarterly_plan_id" text;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "paystack_quarterly_price" numeric(10, 2);--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "paystack_quarterly_plan_code" text;--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "mercadopago_quarterly_price" numeric(10, 2);--> statement-breakpoint
ALTER TABLE "plans" ADD COLUMN "mercadopago_quarterly_plan_id" text;--> statement-breakpoint
ALTER TABLE "sip_phone_numbers" ADD COLUMN "external_fonoster_phone_id" text;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_sip_call_id_sip_calls_id_fk" FOREIGN KEY ("sip_call_id") REFERENCES "public"."sip_calls"("id") ON DELETE set null ON UPDATE no action;