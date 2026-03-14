{{ config(
    tags = ['mart']
)}}

WITH dims AS (
    SELECT DISTINCT
        restaurant_id,
        restaurant_name,
        borough,
        cusisine
    FROM {{ ref('int_restaurant_grades_summary') }}
)

SELECT * FROM dims