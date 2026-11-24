-- A claim's photographs. The bytes live in the evidence files under the claim's id and the
-- photo's id; this table is the list the API reads, and the claim's readiness needs it.
CREATE TABLE photos (
    id TEXT PRIMARY KEY CHECK (length(id) = 32),
    claim_id TEXT NOT NULL REFERENCES claims (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    content_type TEXT NOT NULL CHECK (content_type IN ('image/jpeg', 'image/png')),
    added_at TEXT NOT NULL,
    UNIQUE (claim_id, position)
) STRICT;
