-- Verification queries
SELECT hypertable_name, num_chunks FROM timescaledb_information.hypertables;
SELECT count(*) AS total_rows, min(time) AS first_point, max(time) AS last_point FROM metrics;
SELECT device_id, round(avg(temperature)::numeric, 2) AS avg_temp,
       round(avg(humidity)::numeric, 2) AS avg_humidity
FROM metrics GROUP BY device_id ORDER BY device_id;
SELECT extversion FROM pg_extension WHERE extname = 'timescaledb';
