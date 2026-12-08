
WITH stg_311 AS (
    SELECT *
    FROM {{ ref('stg_nyc_311_dot') }}
),

distinct_statuses AS (
    SELECT DISTINCT
        TRIM(status) AS status
    FROM stg_311
    WHERE status IS NOT NULL
      AND TRIM(status) != ''
),

dimension_status AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['status']) }} AS status_key,
        status
    FROM distinct_statuses
),

unknown_status AS (
    SELECT
        '-1' AS status_key,
        CAST(NULL AS STRING) AS status
)

SELECT * FROM dimension_status

UNION ALL

SELECT * FROM unknown_status
