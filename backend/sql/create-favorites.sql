BEGIN;

CREATE TABLE IF NOT EXISTS favorites (
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    listing_id INTEGER NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, listing_id)
);

ALTER TABLE favorites
    ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'favorites'::regclass
          AND conname = 'favorites_user_id_fkey'
          AND confdeltype <> 'c'
    ) THEN
        ALTER TABLE favorites DROP CONSTRAINT favorites_user_id_fkey;
        ALTER TABLE favorites ADD CONSTRAINT favorites_user_id_fkey
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;

    IF EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'favorites'::regclass
          AND conname = 'favorites_listing_id_fkey'
          AND confdeltype <> 'c'
    ) THEN
        ALTER TABLE favorites DROP CONSTRAINT favorites_listing_id_fkey;
        ALTER TABLE favorites ADD CONSTRAINT favorites_listing_id_fkey
            FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE;
    END IF;
END;
$$;

COMMIT;
