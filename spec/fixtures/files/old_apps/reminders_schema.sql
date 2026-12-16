CREATE TABLE "reminders" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "note_path" varchar NOT NULL, "line" varchar NOT NULL, "directive" varchar NOT NULL, "remind_at" datetime(6), "notified_at" datetime(6), "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, "heading" varchar, "missing_since" datetime(6), "completed_at" datetime(6), "notes" text, "ends_on" date, "starts_on" date, "undoable_until" datetime(6), "undo_remind_at" datetime(6), "undo_notified_at" datetime(6), "block_id" varchar);
CREATE UNIQUE INDEX "index_reminders_on_block_id" ON "reminders" ("block_id");
CREATE INDEX "index_reminders_on_remind_at" ON "reminders" ("remind_at");
CREATE TABLE "users" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "email_address" varchar NOT NULL, "password_digest" varchar NOT NULL, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, "note_folders" json DEFAULT '[]' NOT NULL, "overdue_after_hours" integer DEFAULT 24 NOT NULL, "reminders_note" varchar, "api_token" varchar, "ignored_folders" json DEFAULT '[]' NOT NULL, "reminder_filter" varchar DEFAULT 'all' NOT NULL);
CREATE UNIQUE INDEX "index_users_on_api_token" ON "users" ("api_token");
CREATE UNIQUE INDEX "index_users_on_email_address" ON "users" ("email_address");
CREATE TABLE "push_deliveries" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "push_subscription_id" integer NOT NULL, "title" varchar NOT NULL, "receipt_token" varchar, "accepted_at" datetime(6), "received_at" datetime(6), "shown_at" datetime(6), "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, "reminder_id" integer, CONSTRAINT "fk_rails_76504c3888"
FOREIGN KEY ("push_subscription_id")
  REFERENCES "push_subscriptions" ("id")
, CONSTRAINT "fk_rails_088abeae87"
FOREIGN KEY ("reminder_id")
  REFERENCES "reminders" ("id")
 ON DELETE SET NULL);
CREATE INDEX "index_push_deliveries_on_push_subscription_id" ON "push_deliveries" ("push_subscription_id");
CREATE UNIQUE INDEX "index_push_deliveries_on_receipt_token" ON "push_deliveries" ("receipt_token");
CREATE INDEX "index_push_deliveries_on_reminder_id" ON "push_deliveries" ("reminder_id");
CREATE TABLE "push_subscriptions" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "user_id" integer NOT NULL, "endpoint" varchar NOT NULL, "p256dh_key" varchar NOT NULL, "auth_key" varchar NOT NULL, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, CONSTRAINT "fk_rails_43d43720fc"
FOREIGN KEY ("user_id")
  REFERENCES "users" ("id")
);
CREATE UNIQUE INDEX "index_push_subscriptions_on_endpoint" ON "push_subscriptions" ("endpoint");
CREATE INDEX "index_push_subscriptions_on_user_id" ON "push_subscriptions" ("user_id");
CREATE TABLE "reminder_completions" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "user_id" integer NOT NULL, "reminder_id" integer NOT NULL, "text" varchar NOT NULL, "note_path" varchar NOT NULL, "heading" varchar, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, "block_id" varchar, CONSTRAINT "fk_rails_98ec0844e5"
FOREIGN KEY ("user_id")
  REFERENCES "users" ("id")
);
CREATE INDEX "index_reminder_completions_on_reminder_id" ON "reminder_completions" ("reminder_id");
CREATE INDEX "index_reminder_completions_on_user_id_and_created_at" ON "reminder_completions" ("user_id", "created_at");
CREATE TABLE "sessions" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "user_id" integer NOT NULL, "ip_address" varchar, "user_agent" varchar, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, CONSTRAINT "fk_rails_758836b4f0"
FOREIGN KEY ("user_id")
  REFERENCES "users" ("id")
);
CREATE INDEX "index_sessions_on_user_id" ON "sessions" ("user_id");
CREATE TABLE "schema_migrations" ("version" varchar NOT NULL PRIMARY KEY);
CREATE TABLE "ar_internal_metadata" ("key" varchar NOT NULL PRIMARY KEY, "value" varchar, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL);
