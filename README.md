# Tiger Cloud: my first Hypertable (GHW Open Source Week)

Hands-on for MLH **Global Hack Week: Open Source Week** — *Set up a Tiger Cloud service and create your first Hypertable*.

## What I built

A time-series service on [Tiger Cloud](https://console.cloud.timescale.com/) storing IoT-style sensor readings.

| Item | Value |
| --- | --- |
| Service name | `ghw-open-source` |
| Region | AWS `us-east-1` (N. Virginia) |
| Compute | Shared (free tier, 1 GiB storage) |
| PostgreSQL | 18.7 |
| TimescaleDB | 2.32.2 |
| Hypertable | `public.metrics` — 1 chunk |
| Rows | 289 readings (24 h @ 5 min, 3 devices) |
| Retention policy | `drop_after: 7 days` (job 1001) |

## Schema

```sql
CREATE TABLE metrics (
  time        TIMESTAMPTZ       NOT NULL,
  device_id   TEXT              NOT NULL,
  temperature DOUBLE PRECISION  NULL,
  humidity    DOUBLE PRECISION  NULL
);

SELECT create_hypertable('metrics', by_range('time'));
```

Full script: [`sql/01_create_hypertable.sql`](sql/01_create_hypertable.sql) · verification: [`sql/02_verify.sql`](sql/02_verify.sql)

## Results (actual output)

```
hypertable_name | num_chunks
----------------+-----------
metrics         |          1

 total_rows |      first_point       |       last_point
------------+------------------------+------------------------
        289 | 2026-12-05 17:09:43+00 | 2026-12-06 17:09:43+00

 device_id | avg_temp | avg_humidity | count
-----------+----------+--------------+-------
 sensor-01 |    23.09 |        55.14 |    71
 sensor-02 |    22.80 |    53.06 |   148
 sensor-03 |    23.52 |        54.87 |    70
```

## Screenshot

![Tiger Cloud Explorer showing public.metrics hypertable](screenshots/tiger-cloud-hypertable.png)

The Explorer shows `public.metrics` as a **hypertable**, 88 KiB on disk, 289 rows, 1 chunk, 7-day chunk interval.

## Notes

- `create_hypertable(..., by_range('time'))` is the TimescaleDB 2.13+ syntax; the older two-argument form is deprecated.
- The retention policy job runs in the background, so inserts into old chunks get dropped automatically once they fall out of the 7-day window.
- The service was provisioned on the free shared tier, so the whole exercise costs $0.
