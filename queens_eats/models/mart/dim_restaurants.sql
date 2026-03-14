-- Model: dim_restaurants
-- Description: Dimension Table for unique restaurants in Queens
-- Grain: One row per restaurant_id
-- Source: int_restaurant_grades_summary

{{ config(
    tags = ['mart']
)}}

WITH dims AS (
    SELECT
        restaurant_id,
        restaurant_name,
        borough,
        cuisine
    FROM {{ ref('int_restaurant_grades_summary') }}
    GROUP BY 
        restaurant_id,
        restaurant_name,
        borough,
        cuisine
)

SELECT * FROM dims