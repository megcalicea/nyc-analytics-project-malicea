
-- Model: fct_dot_311_requests
-- Purpose: Fact table for NYC DOT 311 service requests.
-- Grain: One row per unique 311 service request (unique_key).
-- Connects each request to the shared date, geography,
-- and complaint type dimensions.

WITH stg_311 AS (
    SELECT
        request_id,
        SAFE_CAST(created_date AS DATE) AS created_date,
        SAFE_CAST(closed_date AS DATE) AS closed_date,
        borough,
        zip,
        complaint_type,
        descriptor
    FROM {{ ref('stg_nyc_311_dot') }}
),

-- Connect each request to the shared date dimension
-- using the created date
created_dates AS (
    SELECT
        s.*,
        COALESCE(d.date_key, '-1') AS created_date_key
    FROM stg_311 s
    LEFT JOIN {{ ref('dim_date') }} d
        ON s.created_date = d.full_date
),

-- Connect each request to the date dimension
-- using the closed date
closed_dates AS (
    SELECT
        s.*,
        COALESCE(d.date_key, '-1') AS closed_date_key
    FROM created_dates s
    LEFT JOIN {{ ref('dim_date') }} d
        ON s.closed_date = d.full_date
),

-- Connect each request to the shared geography dimension
geography AS (
    SELECT
        s.*,
        COALESCE(g.geography_key, '-1') AS geography_key
    FROM closed_dates s
    LEFT JOIN {{ ref('dim_geography') }} g
        ON s.borough IS NOT DISTINCT FROM g.borough
        AND s.zip IS NOT DISTINCT FROM g.zip
),

-- Connect each request to the DOT complaint type dimension
complaint_types AS (
    SELECT
        s.*,
        COALESCE(c.complaint_type_key, '-1') AS complaint_type_key,
        c.complaint_category
    FROM geography s
    LEFT JOIN {{ ref('dim_complaint_type') }} c
        ON s.complaint_type = c.complaint_type
        AND s.descriptor IS NOT DISTINCT FROM c.descriptor
)

-- Final fact table
SELECT
    request_id,
    created_date_key,
    closed_date_key,
    geography_key,
    complaint_type_key,
    created_date,
    closed_date,
    borough,
    zip,
    complaint_type,
    descriptor,
    complaint_category
FROM complaint_types
WHERE request_id IS NOT NULL
