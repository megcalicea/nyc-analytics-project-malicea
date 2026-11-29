
-- Purpose: Clean and standardize NYC motor vehicle collision records.
-- Grain: One row per unique collision_id.
-- Date scope: January 1, 2020 onward.

WITH source AS (

    SELECT *
    FROM {{ source('raw', 'source_nyc_vehicle_collisions') }}

),

cleaned AS (

    SELECT
        -- Unique collision identifier
        NULLIF(TRIM(collision_id), '') AS collision_id,

        -- Convert source date/time strings into date/time data types
        SAFE_CAST(SUBSTR(TRIM(crash_date), 1, 10) AS DATE) AS crash_date,
        SAFE_CAST(TRIM(crash_time) AS TIME) AS crash_time,

        -- Standardize borough values
        CASE
            WHEN NULLIF(UPPER(TRIM(borough)), '') IS NULL THEN NULL
            WHEN UPPER(TRIM(borough)) = 'MANHATTAN' THEN 'Manhattan'
            WHEN UPPER(TRIM(borough)) = 'BRONX' THEN 'Bronx'
            WHEN UPPER(TRIM(borough)) = 'BROOKLYN' THEN 'Brooklyn'
            WHEN UPPER(TRIM(borough)) = 'QUEENS' THEN 'Queens'
            WHEN UPPER(TRIM(borough)) = 'STATEN ISLAND' THEN 'Staten Island'
            ELSE INITCAP(TRIM(borough))
        END AS borough,

        -- Conformed geographic field name shared with the 311 model.
        -- Retain only valid five-digit ZIP codes; preserve leading zeros.
        CASE
            WHEN REGEXP_CONTAINS(TRIM(zip_code), r'^[0-9]{5}$')
                THEN TRIM(zip_code)
            ELSE NULL
        END AS zip,

        -- Geographic coordinates and location details
        latitude,
        longitude,
        NULLIF(TRIM(location), '') AS location,
        NULLIF(TRIM(on_street_name), '') AS on_street_name,
        NULLIF(TRIM(cross_street_name), '') AS cross_street_name,
        NULLIF(TRIM(off_street_name), '') AS off_street_name,

        -- Overall injury and fatality measures
        number_of_persons_injured,
        number_of_persons_killed,

        -- Pedestrian injury and fatality measures
        number_of_pedestrians_injured,
        number_of_pedestrians_killed,

        -- Cyclist injury and fatality measures
        number_of_cyclist_injured,
        number_of_cyclist_killed,

        -- Motorist injury and fatality measures
        number_of_motorist_injured,
        number_of_motorist_killed,

        -- Contributing factors
        NULLIF(TRIM(contributing_factor_vehicle_1), '') AS contributing_factor_vehicle_1,
        NULLIF(TRIM(contributing_factor_vehicle_2), '') AS contributing_factor_vehicle_2,
        NULLIF(TRIM(contributing_factor_vehicle_3), '') AS contributing_factor_vehicle_3,
        NULLIF(TRIM(contributing_factor_vehicle_4), '') AS contributing_factor_vehicle_4,
        NULLIF(TRIM(contributing_factor_vehicle_5), '') AS contributing_factor_vehicle_5,

        -- Standardize vehicle type column names
        NULLIF(TRIM(vehicle_type_code1), '') AS vehicle_type_1,
        NULLIF(TRIM(vehicle_type_code2), '') AS vehicle_type_2,
        NULLIF(TRIM(vehicle_type_code_3), '') AS vehicle_type_3,
        NULLIF(TRIM(vehicle_type_code_4), '') AS vehicle_type_4,
        NULLIF(TRIM(vehicle_type_code_5), '') AS vehicle_type_5,

        -- Record staging load timestamp
        CURRENT_TIMESTAMP() AS _stg_loaded_at

    FROM source

),

deduplicated AS (

    SELECT *
    FROM cleaned
    WHERE
        collision_id IS NOT NULL
        AND crash_date >= DATE '2020-01-01'

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY collision_id
        ORDER BY collision_id
    ) = 1

)

SELECT *
FROM deduplicated
