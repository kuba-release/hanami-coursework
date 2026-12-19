ALTER TABLE listings
    ADD COLUMN IF NOT EXISTS rejection_reason TEXT;
