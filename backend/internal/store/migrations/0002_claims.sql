-- Claims replace the scaffold's items. Times are RFC 3339 text in UTC, and the child
-- tables carry a position so a claim reads back in the order it was filled in.
CREATE TABLE claims (
    id TEXT PRIMARY KEY,
    reference TEXT NOT NULL UNIQUE CHECK (length(reference) = 9),
    status TEXT NOT NULL CHECK (status IN ('draft', 'ready', 'submitted', 'closed')),
    occurred_at TEXT NOT NULL,
    location TEXT NOT NULL CHECK (length(location) > 0),
    incident_type TEXT NOT NULL CHECK (incident_type IN
        ('collision', 'single_vehicle', 'hit_and_run', 'parked_damage', 'other')),
    description TEXT NOT NULL DEFAULT '',
    police_case_number TEXT NOT NULL DEFAULT '',
    insurer_name TEXT NOT NULL DEFAULT '',
    policy_number TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
) STRICT;

CREATE TABLE vehicles (
    claim_id TEXT NOT NULL REFERENCES claims (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    registration TEXT NOT NULL CHECK (length(registration) > 0),
    make_model TEXT NOT NULL CHECK (length(make_model) > 0),
    PRIMARY KEY (claim_id, position)
) STRICT;

CREATE TABLE people (
    claim_id TEXT NOT NULL REFERENCES claims (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('driver', 'passenger', 'other_party', 'witness')),
    name TEXT NOT NULL CHECK (length(name) > 0),
    phone TEXT NOT NULL DEFAULT '',
    PRIMARY KEY (claim_id, position)
) STRICT;

CREATE TABLE dashcam_refs (
    claim_id TEXT NOT NULL REFERENCES claims (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    description TEXT NOT NULL CHECK (length(description) > 0),
    PRIMARY KEY (claim_id, position)
) STRICT;

DROP TABLE items;
