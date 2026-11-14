-- ====================================================================
-- Script: 00_create_table.sql
-- Description: Creates the 'used_devices' table schema in SQLite.
-- Matches cleaned used device pricing dataset structure without inventing column names.
-- ====================================================================

-- Drop table if it already exists to allow idempotent execution
DROP TABLE IF EXISTS used_devices;

-- Create table 'used_devices'
CREATE TABLE used_devices (
    device_brand TEXT,
    os TEXT,
    screen_size REAL,
    has_4g INTEGER,
    has_5g INTEGER,
    rear_camera_mp REAL,
    front_camera_mp REAL,
    internal_memory REAL,
    ram REAL,
    battery REAL,
    weight REAL,
    release_year INTEGER,
    days_used INTEGER,
    normalized_used_price REAL,
    normalized_new_price REAL
);
