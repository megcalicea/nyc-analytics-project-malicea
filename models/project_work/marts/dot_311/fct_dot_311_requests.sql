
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
        descriptor,
        status
    FROM {{ ref('stg_nyc_311_dot') }}
),

joined_dimensions AS (
    SELECT
        c.request_id,

        COALESCE(d_created.date_key, '-1') AS created_date_key,
        COALESCE(d_closed.date_key, '-1') AS closed_date_key,
        COALESCE(g.geography_key, '-1') AS geography_key,
        COALESCE(ct.complaint_type_key, '-1') AS complaint_type_key,
        COALESCE(s.status_key, '-1') AS status_key,

        c.created_date,
        c.closed_date,
        c.borough,
        c.zip,
        c.complaint_type,
        c.descriptor,
        c.status,

        ct.complaint_category

    FROM stg_311 c

    LEFT JOIN {{ ref('dim_date') }} d_created
        ON c.created_date = d_created.full_date

    LEFT JOIN {{ ref('dim_date') }} d_closed
        ON c.closed_date = d_closed.full_date

    LEFT JOIN {{ ref('dim_geography') }} g
        ON c.borough IS NOT DISTINCT FROM g.borough
        AND c.zip IS NOT DISTINCT FROM g.zip

    LEFT JOIN {{ ref('dim_complaint_type') }} ct
        ON c.complaint_type = ct.complaint_type
        AND c.descriptor IS NOT DISTINCT FROM ct.descriptor

    LEFT JOIN {{ ref('dim_request_status') }} s
        ON TRIM(c.status) = s.status
)

SELECT *
FROM joined_dimensions
WHERE request_id IS NOT NULL
