-- GHW Open Source Week: Set up a Tiger Cloud service and create your first Hypertable
-- Service: ghw-open-source (Tiger Cloud, AWS us-east-1, shared free compute)
-- Engine: PostgreSQL 18.7 + TimescaleDB 2.32.2

-- 1. Plain PostgreSQL table
CREATE TABLE metrics (
  time        TIMESTAMPTZ       NOT NULL,
  device_id   TEXT              NOT NULL,
  temperature DOUBLE PRECISION  NULL,
  humidity    DOUBLE PRECISION  NULL
);

-- 2. Turn it into a hypertable, partitioned by time
SELECT create_hypertable('metrics', by_range('time'));

-- 3. Load 24h of 5-minute sensor readings (3 devices -> 289 rows)
INSERT INTO metrics (time, device_id, temperature, humidity)
SELECT time, device_id, temperature, humidity FROM (
  SELECT generate_series(now() - interval '1 day', now(), interval '5 minutes') AS time,
         (ARRAY['sensor-01','sensor-02','sensor-03'])[1 + (random()*2)::int] AS device_id,
         18 + random()*10 AS temperature,
         40 + random()*30 AS humidity
) s;

-- 4. Keep only 7 days of raw data
SELECT add_retention_policy('metrics', INTERVAL '7 days');
