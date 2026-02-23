-- Initialize database schema
-- This file is executed when the Postgres container is first created

-- Create extensions if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Additional initialization can be added here
