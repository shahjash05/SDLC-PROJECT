-- =============================================================
-- V10__concurrency_and_integrity_constraints.sql
-- Phase 2.3 & 2.4: Optimistic Locking Versions, Case-Insensitive
-- Uniqueness Indexes, and Domain Integrity CHECK Constraints
-- =============================================================

-- 1. Optimistic locking version columns on mutable collaborative entities
ALTER TABLE sprints ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;
ALTER TABLE user_stories ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;
ALTER TABLE documents ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;
ALTER TABLE test_cases ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;
ALTER TABLE defects ADD COLUMN IF NOT EXISTS version BIGINT NOT NULL DEFAULT 0;

-- 2. Case-insensitive PostgreSQL uniqueness indexes to close check-then-act race gaps
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_email_lower ON users (LOWER(email));
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_username_lower ON users (LOWER(username));
CREATE UNIQUE INDEX IF NOT EXISTS uq_org_project_key_lower ON projects (organization_id, LOWER(project_key));
CREATE UNIQUE INDEX IF NOT EXISTS uq_team_org_name_lower ON teams (organization_id, LOWER(name));
CREATE UNIQUE INDEX IF NOT EXISTS uq_project_sprint_name_lower ON sprints (project_id, LOWER(name));
CREATE UNIQUE INDEX IF NOT EXISTS uq_project_document_title_lower ON documents (project_id, LOWER(title));
CREATE UNIQUE INDEX IF NOT EXISTS uq_project_suite_name_lower ON test_suites (project_id, LOWER(name));

-- 3. Database-level CHECK constraints for data integrity
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_sprints_date_range') THEN
        ALTER TABLE sprints
            ADD CONSTRAINT chk_sprints_date_range
            CHECK (start_date IS NULL OR end_date IS NULL OR end_date >= start_date);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_user_stories_number_positive') THEN
        ALTER TABLE user_stories
            ADD CONSTRAINT chk_user_stories_number_positive
            CHECK (story_number > 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_user_stories_points_range') THEN
        ALTER TABLE user_stories
            ADD CONSTRAINT chk_user_stories_points_range
            CHECK (story_points IS NULL OR (story_points >= 0 AND story_points <= 100));
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_tasks_estimated_hours_non_negative') THEN
        ALTER TABLE tasks
            ADD CONSTRAINT chk_tasks_estimated_hours_non_negative
            CHECK (estimated_hours IS NULL OR estimated_hours >= 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_tasks_actual_hours_non_negative') THEN
        ALTER TABLE tasks
            ADD CONSTRAINT chk_tasks_actual_hours_non_negative
            CHECK (actual_hours IS NULL OR actual_hours >= 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_documents_current_version_positive') THEN
        ALTER TABLE documents
            ADD CONSTRAINT chk_documents_current_version_positive
            CHECK (current_version >= 1);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_document_versions_number_positive') THEN
        ALTER TABLE document_versions
            ADD CONSTRAINT chk_document_versions_number_positive
            CHECK (version_number >= 1);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_test_cases_number_positive') THEN
        ALTER TABLE test_cases
            ADD CONSTRAINT chk_test_cases_number_positive
            CHECK (case_number > 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_test_executions_duration_range') THEN
        ALTER TABLE test_executions
            ADD CONSTRAINT chk_test_executions_duration_range
            CHECK (duration_ms IS NULL OR (duration_ms >= 0 AND duration_ms <= 86400000));
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_defects_number_positive') THEN
        ALTER TABLE defects
            ADD CONSTRAINT chk_defects_number_positive
            CHECK (defect_number > 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_org_members_role') THEN
        ALTER TABLE organization_members
            ADD CONSTRAINT chk_org_members_role
            CHECK (role IN ('OWNER', 'ADMIN', 'MEMBER'));
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_team_members_role') THEN
        ALTER TABLE team_members
            ADD CONSTRAINT chk_team_members_role
            CHECK (role IN ('LEADER', 'MEMBER'));
    END IF;
END $$;
