-- Model: stg_restaurant_inspections
-- Description: Staging table for restaurant inspections
-- Grain: One row per restaurant_id + inspection_date + violation_code
--        A single inspection can produce multiple rows if multiple violations were cited
-- Source: raw_restaurant_inspections

{{ config(
    tags =['stg']
    ) }}

WITH source AS (
    SELECT * FROM {{ source('inspections','raw_restaurant_inspections') }}
),

renamed AS (
    SELECT
        camis                   AS restaurant_id,
        dba                     AS restaurant_name,
        boro                    AS borough,
        cuisine_description     AS cuisine,
        inspection_date::date   AS inspection_date,
        inspection_type         AS inspection_type,
        grade                   AS grade,
        grade_date::date        AS grade_date,
        violation_code          AS violation_code,
        violation_description   AS violation_description
    FROM source
)

SELECT * FROM renamed