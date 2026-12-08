
WITH stg_collisions AS (
    SELECT *
    FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}
),

all_factors AS (
    SELECT contributing_factor_vehicle_1 AS contributing_factor
    FROM stg_collisions

    UNION DISTINCT

    SELECT contributing_factor_vehicle_2
    FROM stg_collisions

    UNION DISTINCT

    SELECT contributing_factor_vehicle_3
    FROM stg_collisions

    UNION DISTINCT

    SELECT contributing_factor_vehicle_4
    FROM stg_collisions

    UNION DISTINCT

    SELECT contributing_factor_vehicle_5
    FROM stg_collisions
),

distinct_factors AS (
    SELECT DISTINCT
        TRIM(contributing_factor) AS contributing_factor
    FROM all_factors
    WHERE contributing_factor IS NOT NULL
      AND TRIM(contributing_factor) != ''
),

dimension_factor AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['contributing_factor']) }}
            AS factor_key,
        contributing_factor
    FROM distinct_factors
),

unknown_factor AS (
    SELECT
        '-1' AS factor_key,
        CAST(NULL AS STRING) AS contributing_factor
)

SELECT * FROM dimension_factor

UNION ALL

SELECT * FROM unknown_factor
