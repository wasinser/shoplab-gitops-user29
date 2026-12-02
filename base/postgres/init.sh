#!/bin/sh
# รันครั้งแรกที่ PostgreSQL สร้าง data directory: schema + ข้อมูลตัวอย่าง ShopLab
set -e
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
CREATE SCHEMA IF NOT EXISTS api;
CREATE TABLE IF NOT EXISTS api.orders (
  id         serial PRIMARY KEY,
  customer   text NOT NULL,
  item       text NOT NULL,
  amount     numeric(10,2) NOT NULL,
  status     text NOT NULL DEFAULT 'paid',
  created_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO api.orders (customer, item, amount) VALUES
  ('alice', 'Mechanical Keyboard', 2490),
  ('bob',   'USB-C Hub',            890),
  ('carol', '27-inch Monitor',         7990);
CREATE ROLE web_anon NOLOGIN;
GRANT USAGE ON SCHEMA api TO web_anon;
GRANT SELECT ON api.orders TO web_anon;
CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD '$AUTHENTICATOR_PASSWORD';
GRANT web_anon TO authenticator;
SQL
