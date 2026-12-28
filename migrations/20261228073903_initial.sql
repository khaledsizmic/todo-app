-- Kirak Migration: 20261228073903_initial
-- Generated: 2026-12-28T07:39:03Z
-- + NEW TABLE: tasks
-- + NEW TABLE: kirak_rate_limits
-- + NEW TABLE: ai_conversations
-- + NEW TABLE: ai_approvals
-- + NEW TABLE: integration_webhook_events
-- + NEW TABLE: integration_connections
-- + NEW TABLE: notifications
-- + NEW TABLE: notification_preferences
-- + NEW TABLE: users
-- + NEW TABLE: auth_tokens
-- + NEW TABLE: auth_social
-- + NEW TABLE: auth_mfa
-- + NEW TABLE: auth_mfa_backup_codes
-- + NEW TABLE: auth_codes
-- + NEW TABLE: auth_oauth_clients
-- + NEW TABLE: auth_oauth_grants
-- + NEW TABLE: auth_token_blacklist

-- BEGIN:MYSQL
CREATE TABLE IF NOT EXISTS `tasks` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `title` VARCHAR(200) NOT NULL,
    `done` TINYINT(1) DEFAULT 0,
    `owner` CHAR(36),
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_tasks_owner` ON `tasks` (`owner`);

CREATE TABLE IF NOT EXISTS `kirak_rate_limits` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `key` VARCHAR(255) NOT NULL,
    `count` INT NOT NULL DEFAULT 1,
    `window_start` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ai_conversations` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `conversation_id` VARCHAR(255) NOT NULL,
    `user_id` CHAR(36),
    `messages` TEXT NOT NULL,
    `expires_at` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`conversation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_ai_conversations_user_id` ON `ai_conversations` (`user_id`);

CREATE TABLE IF NOT EXISTS `ai_approvals` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `approval_id` VARCHAR(64) NOT NULL,
    `user_id` CHAR(36),
    `agent_name` VARCHAR(255),
    `state` TEXT NOT NULL,
    `expires_at` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`approval_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_ai_approvals_user_id` ON `ai_approvals` (`user_id`);
CREATE INDEX `idx_ai_approvals_expires_at` ON `ai_approvals` (`expires_at`);

CREATE TABLE IF NOT EXISTS `integration_webhook_events` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `integration` VARCHAR(64) NOT NULL,
    `delivery_id` VARCHAR(255) NOT NULL,
    `event` VARCHAR(255),
    `connection_id` CHAR(36),
    `status` VARCHAR(255) NOT NULL DEFAULT 'processing',
    `attempts` INT NOT NULL DEFAULT 0,
    `lease_until` DATETIME,
    `last_error` VARCHAR(64),
    `payload` TEXT,
    `received_at` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE UNIQUE INDEX `uq_integration_webhook_events_integration_delivery_id` ON `integration_webhook_events` (`integration`, `delivery_id`);
CREATE INDEX `idx_integration_webhook_events_received_at` ON `integration_webhook_events` (`received_at`);
CREATE INDEX `idx_integration_webhook_events_status_lease_until` ON `integration_webhook_events` (`status`, `lease_until`);

CREATE TABLE IF NOT EXISTS `integration_connections` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `integration` VARCHAR(64) NOT NULL,
    `user_id` CHAR(36),
    `account_id` VARCHAR(255) DEFAULT '',
    `account_label` VARCHAR(255),
    `status` VARCHAR(255) NOT NULL DEFAULT 'active',
    `scopes` TEXT,
    `credentials` TEXT,
    `connection_values` TEXT,
    `key_id` VARCHAR(8),
    `expires_at` DATETIME,
    `refresh_expires_at` DATETIME,
    `sites` TEXT,
    `site_id` VARCHAR(255),
    `version` INT NOT NULL DEFAULT 1,
    `refresh_lease_until` DATETIME NOT NULL DEFAULT '1970-01-01T00:00:00',
    `last_error` VARCHAR(64),
    `last_used_at` DATETIME,
    `refreshed_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE UNIQUE INDEX `uq_integration_connections_integration_user_id_account_id` ON `integration_connections` (`integration`, `user_id`, `account_id`);
CREATE INDEX `idx_integration_connections_user_id_integration` ON `integration_connections` (`user_id`, `integration`);
CREATE INDEX `idx_integration_connections_status_expires_at` ON `integration_connections` (`status`, `expires_at`);

CREATE TABLE IF NOT EXISTS `notifications_messages` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `type` VARCHAR(255) NOT NULL DEFAULT 'info',
    `event_type` VARCHAR(255),
    `title` VARCHAR(255) NOT NULL,
    `message` TEXT NOT NULL,
    `data` TEXT,
    `link` VARCHAR(255),
    `read_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_notifications_messages_user_id` ON `notifications_messages` (`user_id`);

CREATE TABLE IF NOT EXISTS `notifications_preferences` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `preference_type` VARCHAR(255) NOT NULL,
    `channel` VARCHAR(255),
    `event_type` VARCHAR(255),
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_notifications_preferences_user_id` ON `notifications_preferences` (`user_id`);

CREATE TABLE IF NOT EXISTS `users` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `email` VARCHAR(255),
    `password` VARCHAR(255),
    `first_name` VARCHAR(255),
    `last_name` VARCHAR(255),
    `phone_number` VARCHAR(255),
    `role` VARCHAR(50) NOT NULL DEFAULT 'user',
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `is_verified` TINYINT(1) NOT NULL DEFAULT 0,
    `last_login_at` DATETIME,
    `device_token` VARCHAR(255),
    `closed_at` DATETIME,
    `purge_at` DATETIME,
    `closed_by` VARCHAR(64),
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME,
    UNIQUE (`email`),
    UNIQUE (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_users_purge_at` ON `users` (`purge_at`);

CREATE TABLE IF NOT EXISTS `auth_tokens` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `token_hash` VARCHAR(255) NOT NULL,
    `token_type` VARCHAR(255) NOT NULL DEFAULT 'refresh',
    `ip_address` VARCHAR(255),
    `user_agent` VARCHAR(255),
    `expires_at` DATETIME,
    `name` VARCHAR(255),
    `key_prefix` VARCHAR(255),
    `last_used_at` DATETIME,
    `family_id` VARCHAR(255),
    `rotated_at` DATETIME,
    `scopes` TEXT,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`token_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_tokens_user_id` ON `auth_tokens` (`user_id`);
CREATE INDEX `idx_auth_tokens_family_id` ON `auth_tokens` (`family_id`);

CREATE TABLE IF NOT EXISTS `auth_social` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `provider` VARCHAR(255) NOT NULL,
    `uid` VARCHAR(255) NOT NULL,
    `user_id` CHAR(36) NOT NULL,
    `extra_data` TEXT,
    `key_id` VARCHAR(8),
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_social_user_id` ON `auth_social` (`user_id`);
CREATE UNIQUE INDEX `uq_auth_social_provider_uid` ON `auth_social` (`provider`, `uid`);

CREATE TABLE IF NOT EXISTS `auth_mfa` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `name` VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    `totp_secret` TEXT,
    `key_id` VARCHAR(8),
    `confirmed_at` DATETIME,
    `last_used_step` INT NOT NULL DEFAULT 0,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_mfa_user_id` ON `auth_mfa` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_mfa_backup_codes` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `codes` TEXT NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `auth_codes` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `channel` VARCHAR(16) NOT NULL,
    `destination` VARCHAR(255) NOT NULL,
    `purpose` VARCHAR(64) NOT NULL,
    `user_id` CHAR(36),
    `otp_hash` VARCHAR(255) NOT NULL,
    `attempts` INT NOT NULL DEFAULT 0,
    `expires_at` DATETIME NOT NULL,
    `used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_codes_destination_purpose` ON `auth_codes` (`destination`, `purpose`);
CREATE INDEX `idx_auth_codes_user_id` ON `auth_codes` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_oauth_clients` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `uri` VARCHAR(500),
    `redirect_uris` TEXT NOT NULL,
    `registered_by` VARCHAR(255) NOT NULL,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_oauth_clients_registered_by_last_used_at` ON `auth_oauth_clients` (`registered_by`, `last_used_at`);

CREATE TABLE IF NOT EXISTS `auth_oauth_grants` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `family_id` VARCHAR(36) NOT NULL,
    `user_id` CHAR(36) NOT NULL,
    `client_id` VARCHAR(500) NOT NULL,
    `client_name` VARCHAR(100) NOT NULL,
    `client_uri` VARCHAR(500),
    `server` VARCHAR(255) NOT NULL,
    `scope` VARCHAR(255) NOT NULL,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`family_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_oauth_grants_user_id` ON `auth_oauth_grants` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_token_blacklist` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `jti` VARCHAR(255) NOT NULL,
    `expires_at` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`jti`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
-- END:MYSQL

-- BEGIN:POSTGRESQL
CREATE TABLE IF NOT EXISTS "tasks" (
    "id" UUID NOT NULL PRIMARY KEY,
    "title" VARCHAR(200) NOT NULL,
    "done" BOOLEAN DEFAULT FALSE,
    "owner" UUID,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_tasks_owner" ON "tasks" ("owner");

CREATE TABLE IF NOT EXISTS "kirak_rate_limits" (
    "id" BIGSERIAL PRIMARY KEY,
    "key" VARCHAR(255) NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 1,
    "window_start" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("key")
);

CREATE TABLE IF NOT EXISTS "ai_conversations" (
    "id" UUID NOT NULL PRIMARY KEY,
    "conversation_id" VARCHAR(255) NOT NULL,
    "user_id" UUID,
    "messages" TEXT NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("conversation_id")
);
CREATE INDEX "idx_ai_conversations_user_id" ON "ai_conversations" ("user_id");

CREATE TABLE IF NOT EXISTS "ai_approvals" (
    "id" UUID NOT NULL PRIMARY KEY,
    "approval_id" VARCHAR(64) NOT NULL,
    "user_id" UUID,
    "agent_name" VARCHAR(255),
    "state" TEXT NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("approval_id")
);
CREATE INDEX "idx_ai_approvals_user_id" ON "ai_approvals" ("user_id");
CREATE INDEX "idx_ai_approvals_expires_at" ON "ai_approvals" ("expires_at");

CREATE TABLE IF NOT EXISTS "integration_webhook_events" (
    "id" UUID NOT NULL PRIMARY KEY,
    "integration" VARCHAR(64) NOT NULL,
    "delivery_id" VARCHAR(255) NOT NULL,
    "event" VARCHAR(255),
    "connection_id" UUID,
    "status" VARCHAR(255) NOT NULL DEFAULT 'processing',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lease_until" TIMESTAMP,
    "last_error" VARCHAR(64),
    "payload" JSONB,
    "received_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX "uq_integration_webhook_events_integration_delivery_id" ON "integration_webhook_events" ("integration", "delivery_id");
CREATE INDEX "idx_integration_webhook_events_received_at" ON "integration_webhook_events" ("received_at");
CREATE INDEX "idx_integration_webhook_events_status_lease_until" ON "integration_webhook_events" ("status", "lease_until");

CREATE TABLE IF NOT EXISTS "integration_connections" (
    "id" UUID NOT NULL PRIMARY KEY,
    "integration" VARCHAR(64) NOT NULL,
    "user_id" UUID,
    "account_id" VARCHAR(255) DEFAULT '',
    "account_label" VARCHAR(255),
    "status" VARCHAR(255) NOT NULL DEFAULT 'active',
    "scopes" TEXT,
    "credentials" TEXT,
    "connection_values" JSONB,
    "key_id" VARCHAR(8),
    "expires_at" TIMESTAMP,
    "refresh_expires_at" TIMESTAMP,
    "sites" JSONB,
    "site_id" VARCHAR(255),
    "version" INTEGER NOT NULL DEFAULT 1,
    "refresh_lease_until" TIMESTAMP NOT NULL DEFAULT '1970-01-01T00:00:00',
    "last_error" VARCHAR(64),
    "last_used_at" TIMESTAMP,
    "refreshed_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX "uq_integration_connections_integration_user_id_account_id" ON "integration_connections" ("integration", "user_id", "account_id");
CREATE INDEX "idx_integration_connections_user_id_integration" ON "integration_connections" ("user_id", "integration");
CREATE INDEX "idx_integration_connections_status_expires_at" ON "integration_connections" ("status", "expires_at");

CREATE TABLE IF NOT EXISTS "notifications_messages" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "type" VARCHAR(255) NOT NULL DEFAULT 'info',
    "event_type" VARCHAR(255),
    "title" VARCHAR(255) NOT NULL,
    "message" TEXT NOT NULL,
    "data" JSONB,
    "link" VARCHAR(255),
    "read_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_notifications_messages_user_id" ON "notifications_messages" ("user_id");

CREATE TABLE IF NOT EXISTS "notifications_preferences" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "preference_type" VARCHAR(255) NOT NULL,
    "channel" VARCHAR(255),
    "event_type" VARCHAR(255),
    "enabled" BOOLEAN NOT NULL DEFAULT TRUE,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_notifications_preferences_user_id" ON "notifications_preferences" ("user_id");

CREATE TABLE IF NOT EXISTS "users" (
    "id" UUID NOT NULL PRIMARY KEY,
    "email" VARCHAR(255),
    "password" VARCHAR(255),
    "first_name" VARCHAR(255),
    "last_name" VARCHAR(255),
    "phone_number" VARCHAR(255),
    "role" VARCHAR(50) NOT NULL DEFAULT 'user',
    "is_active" BOOLEAN NOT NULL DEFAULT TRUE,
    "is_verified" BOOLEAN NOT NULL DEFAULT FALSE,
    "last_login_at" TIMESTAMP,
    "device_token" VARCHAR(255),
    "closed_at" TIMESTAMP,
    "purge_at" TIMESTAMP,
    "closed_by" VARCHAR(64),
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "deleted_at" TIMESTAMP,
    UNIQUE ("email"),
    UNIQUE ("phone_number")
);
CREATE INDEX "idx_users_purge_at" ON "users" ("purge_at");

CREATE TABLE IF NOT EXISTS "auth_tokens" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "token_type" VARCHAR(255) NOT NULL DEFAULT 'refresh',
    "ip_address" VARCHAR(255),
    "user_agent" VARCHAR(255),
    "expires_at" TIMESTAMP,
    "name" VARCHAR(255),
    "key_prefix" VARCHAR(255),
    "last_used_at" TIMESTAMP,
    "family_id" VARCHAR(255),
    "rotated_at" TIMESTAMP,
    "scopes" JSONB,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("token_hash")
);
CREATE INDEX "idx_auth_tokens_user_id" ON "auth_tokens" ("user_id");
CREATE INDEX "idx_auth_tokens_family_id" ON "auth_tokens" ("family_id");

CREATE TABLE IF NOT EXISTS "auth_social" (
    "id" UUID NOT NULL PRIMARY KEY,
    "provider" VARCHAR(255) NOT NULL,
    "uid" VARCHAR(255) NOT NULL,
    "user_id" UUID NOT NULL,
    "extra_data" TEXT,
    "key_id" VARCHAR(8),
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_social_user_id" ON "auth_social" ("user_id");
CREATE UNIQUE INDEX "uq_auth_social_provider_uid" ON "auth_social" ("provider", "uid");

CREATE TABLE IF NOT EXISTS "auth_mfa" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "name" VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    "totp_secret" TEXT,
    "key_id" VARCHAR(8),
    "confirmed_at" TIMESTAMP,
    "last_used_step" INTEGER NOT NULL DEFAULT 0,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_mfa_user_id" ON "auth_mfa" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_mfa_backup_codes" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "codes" TEXT NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("user_id")
);

CREATE TABLE IF NOT EXISTS "auth_codes" (
    "id" UUID NOT NULL PRIMARY KEY,
    "channel" VARCHAR(16) NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "purpose" VARCHAR(64) NOT NULL,
    "user_id" UUID,
    "otp_hash" VARCHAR(255) NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMP NOT NULL,
    "used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_codes_destination_purpose" ON "auth_codes" ("destination", "purpose");
CREATE INDEX "idx_auth_codes_user_id" ON "auth_codes" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_oauth_clients" (
    "id" UUID NOT NULL PRIMARY KEY,
    "name" VARCHAR(100) NOT NULL,
    "uri" VARCHAR(500),
    "redirect_uris" JSONB NOT NULL,
    "registered_by" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_oauth_clients_registered_by_last_used_at" ON "auth_oauth_clients" ("registered_by", "last_used_at");

CREATE TABLE IF NOT EXISTS "auth_oauth_grants" (
    "id" UUID NOT NULL PRIMARY KEY,
    "family_id" VARCHAR(36) NOT NULL,
    "user_id" UUID NOT NULL,
    "client_id" VARCHAR(500) NOT NULL,
    "client_name" VARCHAR(100) NOT NULL,
    "client_uri" VARCHAR(500),
    "server" VARCHAR(255) NOT NULL,
    "scope" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("family_id")
);
CREATE INDEX "idx_auth_oauth_grants_user_id" ON "auth_oauth_grants" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_token_blacklist" (
    "id" BIGSERIAL PRIMARY KEY,
    "jti" VARCHAR(255) NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("jti")
);
-- END:POSTGRESQL

-- BEGIN:SQLITE
CREATE TABLE IF NOT EXISTS "tasks" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "title" VARCHAR(200) NOT NULL,
    "done" BOOLEAN DEFAULT 0,
    "owner" CHAR(36),
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_tasks_owner" ON "tasks" ("owner");

CREATE TABLE IF NOT EXISTS "kirak_rate_limits" (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "key" VARCHAR(255) NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 1,
    "window_start" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("key")
);

CREATE TABLE IF NOT EXISTS "ai_conversations" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "conversation_id" VARCHAR(255) NOT NULL,
    "user_id" CHAR(36),
    "messages" TEXT NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("conversation_id")
);
CREATE INDEX "idx_ai_conversations_user_id" ON "ai_conversations" ("user_id");

CREATE TABLE IF NOT EXISTS "ai_approvals" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "approval_id" VARCHAR(64) NOT NULL,
    "user_id" CHAR(36),
    "agent_name" VARCHAR(255),
    "state" TEXT NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("approval_id")
);
CREATE INDEX "idx_ai_approvals_user_id" ON "ai_approvals" ("user_id");
CREATE INDEX "idx_ai_approvals_expires_at" ON "ai_approvals" ("expires_at");

CREATE TABLE IF NOT EXISTS "integration_webhook_events" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "integration" VARCHAR(64) NOT NULL,
    "delivery_id" VARCHAR(255) NOT NULL,
    "event" VARCHAR(255),
    "connection_id" CHAR(36),
    "status" VARCHAR(255) NOT NULL DEFAULT 'processing',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lease_until" TIMESTAMP,
    "last_error" VARCHAR(64),
    "payload" TEXT,
    "received_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX "uq_integration_webhook_events_integration_delivery_id" ON "integration_webhook_events" ("integration", "delivery_id");
CREATE INDEX "idx_integration_webhook_events_received_at" ON "integration_webhook_events" ("received_at");
CREATE INDEX "idx_integration_webhook_events_status_lease_until" ON "integration_webhook_events" ("status", "lease_until");

CREATE TABLE IF NOT EXISTS "integration_connections" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "integration" VARCHAR(64) NOT NULL,
    "user_id" CHAR(36),
    "account_id" VARCHAR(255) DEFAULT '',
    "account_label" VARCHAR(255),
    "status" VARCHAR(255) NOT NULL DEFAULT 'active',
    "scopes" TEXT,
    "credentials" TEXT,
    "connection_values" TEXT,
    "key_id" VARCHAR(8),
    "expires_at" TIMESTAMP,
    "refresh_expires_at" TIMESTAMP,
    "sites" TEXT,
    "site_id" VARCHAR(255),
    "version" INTEGER NOT NULL DEFAULT 1,
    "refresh_lease_until" TIMESTAMP NOT NULL DEFAULT '1970-01-01T00:00:00',
    "last_error" VARCHAR(64),
    "last_used_at" TIMESTAMP,
    "refreshed_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX "uq_integration_connections_integration_user_id_account_id" ON "integration_connections" ("integration", "user_id", "account_id");
CREATE INDEX "idx_integration_connections_user_id_integration" ON "integration_connections" ("user_id", "integration");
CREATE INDEX "idx_integration_connections_status_expires_at" ON "integration_connections" ("status", "expires_at");

CREATE TABLE IF NOT EXISTS "notifications_messages" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "type" VARCHAR(255) NOT NULL DEFAULT 'info',
    "event_type" VARCHAR(255),
    "title" VARCHAR(255) NOT NULL,
    "message" TEXT NOT NULL,
    "data" TEXT,
    "link" VARCHAR(255),
    "read_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_notifications_messages_user_id" ON "notifications_messages" ("user_id");

CREATE TABLE IF NOT EXISTS "notifications_preferences" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "preference_type" VARCHAR(255) NOT NULL,
    "channel" VARCHAR(255),
    "event_type" VARCHAR(255),
    "enabled" BOOLEAN NOT NULL DEFAULT 1,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_notifications_preferences_user_id" ON "notifications_preferences" ("user_id");

CREATE TABLE IF NOT EXISTS "users" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "email" VARCHAR(255),
    "password" VARCHAR(255),
    "first_name" VARCHAR(255),
    "last_name" VARCHAR(255),
    "phone_number" VARCHAR(255),
    "role" VARCHAR(50) NOT NULL DEFAULT 'user',
    "is_active" BOOLEAN NOT NULL DEFAULT 1,
    "is_verified" BOOLEAN NOT NULL DEFAULT 0,
    "last_login_at" TIMESTAMP,
    "device_token" VARCHAR(255),
    "closed_at" TIMESTAMP,
    "purge_at" TIMESTAMP,
    "closed_by" VARCHAR(64),
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP,
    UNIQUE ("email"),
    UNIQUE ("phone_number")
);
CREATE INDEX "idx_users_purge_at" ON "users" ("purge_at");

CREATE TABLE IF NOT EXISTS "auth_tokens" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "token_type" VARCHAR(255) NOT NULL DEFAULT 'refresh',
    "ip_address" VARCHAR(255),
    "user_agent" VARCHAR(255),
    "expires_at" TIMESTAMP,
    "name" VARCHAR(255),
    "key_prefix" VARCHAR(255),
    "last_used_at" TIMESTAMP,
    "family_id" VARCHAR(255),
    "rotated_at" TIMESTAMP,
    "scopes" TEXT,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("token_hash")
);
CREATE INDEX "idx_auth_tokens_user_id" ON "auth_tokens" ("user_id");
CREATE INDEX "idx_auth_tokens_family_id" ON "auth_tokens" ("family_id");

CREATE TABLE IF NOT EXISTS "auth_social" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "provider" VARCHAR(255) NOT NULL,
    "uid" VARCHAR(255) NOT NULL,
    "user_id" CHAR(36) NOT NULL,
    "extra_data" TEXT,
    "key_id" VARCHAR(8),
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_social_user_id" ON "auth_social" ("user_id");
CREATE UNIQUE INDEX "uq_auth_social_provider_uid" ON "auth_social" ("provider", "uid");

CREATE TABLE IF NOT EXISTS "auth_mfa" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "name" VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    "totp_secret" TEXT,
    "key_id" VARCHAR(8),
    "confirmed_at" TIMESTAMP,
    "last_used_step" INTEGER NOT NULL DEFAULT 0,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_mfa_user_id" ON "auth_mfa" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_mfa_backup_codes" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "codes" TEXT NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("user_id")
);

CREATE TABLE IF NOT EXISTS "auth_codes" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "channel" VARCHAR(16) NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "purpose" VARCHAR(64) NOT NULL,
    "user_id" CHAR(36),
    "otp_hash" VARCHAR(255) NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMP NOT NULL,
    "used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_codes_destination_purpose" ON "auth_codes" ("destination", "purpose");
CREATE INDEX "idx_auth_codes_user_id" ON "auth_codes" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_oauth_clients" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "name" VARCHAR(100) NOT NULL,
    "uri" VARCHAR(500),
    "redirect_uris" TEXT NOT NULL,
    "registered_by" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_oauth_clients_registered_by_last_used_at" ON "auth_oauth_clients" ("registered_by", "last_used_at");

CREATE TABLE IF NOT EXISTS "auth_oauth_grants" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "family_id" VARCHAR(36) NOT NULL,
    "user_id" CHAR(36) NOT NULL,
    "client_id" VARCHAR(500) NOT NULL,
    "client_name" VARCHAR(100) NOT NULL,
    "client_uri" VARCHAR(500),
    "server" VARCHAR(255) NOT NULL,
    "scope" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("family_id")
);
CREATE INDEX "idx_auth_oauth_grants_user_id" ON "auth_oauth_grants" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_token_blacklist" (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "jti" VARCHAR(255) NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("jti")
);
-- END:SQLITE
