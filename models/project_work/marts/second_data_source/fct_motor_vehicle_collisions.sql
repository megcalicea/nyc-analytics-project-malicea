
WITH stg_collisions AS (
    SELECT
        collision_id,
        crash_date,
        crash_time,
        borough,
        zip,
        latitude,
        longitude,
        location,
        on_street_name,
        cross_street_name,
        off_street_name,

        number_of_persons_injured,
        number_of_persons_killed,
        number_of_pedestrians_injured,
        number_of_pedestrians_killed,
        number_of_cyclist_injured,
        number_of_cyclist_killed,
        number_of_motorist_injured,
        number_of_motorist_killed,

        contributing_factor_vehicle_1,
        contributing_factor_vehicle_2,
        contributing_factor_vehicle_3,
        contributing_factor_vehicle_4,
        contributing_factor_vehicle_5,

        vehicle_type_1,
        vehicle_type_2,
        vehicle_type_3,
        vehicle_type_4,
        vehicle_type_5

    FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}
),

joined_dimensions AS (
    SELECT
        c.collision_id,

        COALESCE(d.date_key, '-1') AS crash_date_key,
        COALESCE(g.geography_key, '-1') AS geography_key,

        COALESCE(f1.factor_key, '-1') AS factor_1_key,
        COALESCE(f2.factor_key, '-1') AS factor_2_key,

        c.crash_date,
        c.crash_time,
        c.borough,
        c.zip,
        c.latitude,
        c.longitude,
        c.location,

        c.on_street_name,
        c.cross_street_name,
        c.off_street_name,

        c.number_of_persons_injured,
        c.number_of_persons_killed,
        c.number_of_pedestrians_injured,
        c.number_of_pedestrians_killed,
        c.number_of_cyclist_injured,
        c.number_of_cyclist_killed,
        c.number_of_motorist_injured,
        c.number_of_motorist_killed,

        c.contributing_factor_vehicle_1,
        c.contributing_factor_vehicle_2,
        c.contributing_factor_vehicle_3,
        c.contributing_factor_vehicle_4,
        c.contributing_factor_vehicle_5,

        c.vehicle_type_1,
        c.vehicle_type_2,
        c.vehicle_type_3,
        c.vehicle_type_4,
        c.vehicle_type_5

    FROM stg_collisions c

    LEFT JOIN {{ ref('dim_date') }} d
        ON c.crash_date = d.full_date

    LEFT JOIN {{ ref('dim_geography') }} g
        ON c.borough IS NOT DISTINCT FROM g.borough
        AND c.zip IS NOT DISTINCT FROM g.zip

    LEFT JOIN {{ ref('dim_contributing_factor') }} f1
        ON TRIM(c.contributing_factor_vehicle_1)
           = f1.contributing_factor

    LEFT JOIN {{ ref('dim_contributing_factor') }} f2
        ON TRIM(c.contributing_factor_vehicle_2)
           = f2.contributing_factor
)

SELECT *
FROM joined_dimensions
WHERE collision_id IS NOT NULL
