
-- Model: dim_complaint_type
-- Purpose: Categorize NYC DOT 311 service request complaint types.
--
-- Grain: One row per distinct combination of complaint_type
-- and descriptor.

-- Reference the NYC DOT 311 staging model
WITH stg_311 AS (

    SELECT *
    FROM {{ ref('stg_nyc_311_dot') }}

),

-- Collect distinct complaint types and descriptors
distinct_complaint_types AS (

    SELECT DISTINCT
        complaint_type,
        descriptor
    FROM stg_311
    WHERE complaint_type IS NOT NULL

),

-- Create derived complaint categories based on descriptor keywords
enriched AS (

    SELECT
        complaint_type,
        descriptor,

        -- Derived category based on keywords in the descriptor
        -- Matching is case insensitive
        CASE
            WHEN LOWER(descriptor) LIKE '%sidewalk%' THEN 'sidewalk'
            WHEN LOWER(descriptor) LIKE '%street%' THEN 'street'
            WHEN LOWER(descriptor) LIKE '%bike%' THEN 'bike'
            WHEN LOWER(descriptor) LIKE '%highway%' THEN 'highway'
            ELSE 'other'
        END AS complaint_category

    FROM distinct_complaint_types

),

-- Generate a unique surrogate key for each complaint combination
dim_complaint_type AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'complaint_type', 'descriptor'
        ]) }} AS complaint_type_key,

        complaint_type,
        descriptor,
        complaint_category

    FROM enriched

)

SELECT *
FROM dim_complaint_type
