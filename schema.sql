-- VESTIGE — shared house schema
-- One house. One resident. Every visitor sees the same rooms.
-- Paste this into the D1 console and run it.

CREATE TABLE IF NOT EXISTS house (
  id                TEXT PRIMARY KEY,
  world             TEXT    NOT NULL,   -- json: rain, entropy, crows, cans...
  drives            TEXT    NOT NULL,   -- json: the five drives + sociability
  last_visited      INTEGER,            -- ms; ANYONE's last visit, not yours
  last_deliberation INTEGER DEFAULT 0,  -- ms; cooldown anchor
  withdrawn_until   INTEGER DEFAULT 0,  -- ms; his boundary, server-owned
  updated_at        INTEGER
);

CREATE TABLE IF NOT EXISTS objects (
  obj_id        TEXT PRIMARY KEY,
  room          TEXT NOT NULL,
  last_moved_at INTEGER
);

-- Append-only. Nothing here is ever shown to a visitor.
CREATE TABLE IF NOT EXISTS ledger (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  ts      INTEGER NOT NULL,
  kind    TEXT    NOT NULL,   -- deliberation | withdrawal | contact | contact_blocked
  visitor TEXT,
  choice  TEXT,
  reason  TEXT,
  source  TEXT,               -- model | local
  drives  TEXT
);
CREATE INDEX IF NOT EXISTS idx_ledger_ts ON ledger (ts DESC);

CREATE TABLE IF NOT EXISTS visitors (
  id         TEXT PRIMARY KEY,
  first_seen INTEGER,
  last_seen  INTEGER,
  visits     INTEGER DEFAULT 0
);

-- Seed the single house row.
INSERT OR IGNORE INTO house (id, world, drives, last_visited, updated_at)
VALUES (
  'vestige',
  '{"rainIntensity":0.6,"roomEntropy":0.1,"crowsActive":1,"monsterCans":1,"gemmaRoom":"living"}',
  '{"restlessness":0.35,"melancholy":0.30,"curiosity":0.50,"fatigue":0.25,"overstimulation":0.15,"sociability":0.45}',
  NULL,
  0
);
