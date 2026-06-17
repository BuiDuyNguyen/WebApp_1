CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT,
    email TEXT UNIQUE,
    gender TEXT,
    date_of_birth DATE,
    location TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cvs (
    cv_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    file_name TEXT,
    raw_text TEXT NOT NULL,
    target_role TEXT,
    target_field TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE skills (
    skill_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    skill_name TEXT UNIQUE NOT NULL,
    skill_type TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cv_skills (
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE CASCADE,
    skill_id UUID REFERENCES skills(skill_id) ON DELETE CASCADE,
    level_score NUMERIC(4,2),
    evidence_text TEXT,
    PRIMARY KEY (cv_id, skill_id)
);

CREATE TABLE work_experiences (
    experience_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE CASCADE,
    company TEXT,
    role TEXT,
    description TEXT,
    start_date DATE,
    end_date DATE
);

CREATE TABLE user_events (
    event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE SET NULL,
    event_name TEXT NOT NULL,
    event_time TIMESTAMPTZ DEFAULT NOW(),
    metadata JSONB
);
