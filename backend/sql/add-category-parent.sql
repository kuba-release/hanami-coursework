BEGIN;

ALTER TABLE categories
    ADD COLUMN IF NOT EXISTS parent_id INTEGER REFERENCES categories(id) ON DELETE RESTRICT;

CREATE INDEX IF NOT EXISTS categories_parent_id_idx ON categories(parent_id);

COMMIT;
