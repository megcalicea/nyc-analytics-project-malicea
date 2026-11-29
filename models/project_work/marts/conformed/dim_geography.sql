
-- Model: dim_geography
-- Purpose: Shared geography dimension for NYC DOT 311
-- service requests and NYC motor vehicle collisions.
--
-- Grain: One row per distinct combination of borough and ZIP.
--
-- This dimension allows both datasets to be analyzed
-- consistently by geographic location.

-- Reference the two staging models
WITH stg_311 AS (

    SELECT *
    FROM {{ ref('stg_nyc_311_dot') }}

),

stg_second AS (

    SELECT *
    FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}

),

-- Collect all unique borough and ZIP combinations
-- from both data sources
all_geographies AS (

    -- NYC DOT 311 geographic combinations
    SELECT DISTINCT
        borough,
        zip
    FROM stg_311
    WHERE borough IS NOT NULL
       OR zip IS NOT NULL

    UNION DISTINCT

    -- NYC motor vehicle collision geographic combinations
    SELECT DISTINCT
        borough,
        zip
    FROM stg_second
    WHERE borough IS NOT NULL
       OR zip IS NOT NULL

),

-- Build the shared geography dimension
geography_dimension AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'borough', 'zip'
        ]) }} AS geography_key,

        borough,
        zip

    FROM all_geographies

),

-- Add a placeholder row to represent missing geographic data
null_placeholder AS (

    SELECT
        '-1' AS geography_key,
        CAST(NULL AS STRING) AS borough,
        CAST(NULL AS STRING) AS zip

)

-- Combine actual geographic combinations with placeholder
SELECT * FROM geography_dimension

UNION ALL

SELECT * FROM null_placeholder
