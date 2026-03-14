-- Model: int_restaurant_inspections
-- Description: Aggregates inspection violations to one row per restaurant
--              showing only the most recent inspection with grade and violation summary
-- Grain: Reflects most recent graded inspection per restaurant. One row per restaurant_id 
--      (most recent inspection only and graded, excluding (N) and (NULL) grades)
-- Source: stg_restaurant_inspections

{{ config(
    tags = ['int']
)}}

-- aggregating on the restaurant_id level, should be one row per id and inspection_date
-- concat violation codes and descriptions
WITH agg AS (
    SELECT
        restaurant_id,
        restaurant_name,
        borough,
        cuisine,
        inspection_date,
        inspection_type,
        grade,
        grade_date,
        COUNT(violation_code)                                                   AS total_violations, 
        STRING_AGG(violation_code, ', ')                                        AS violations_codes,
        STRING_AGG(violation_description, ', ')                                 AS violation_descriptions
    FROM {{ ref("stg_restaurant_inspections")}}
    WHERE grade IS NOT NULL AND grade != 'N'-- removing rows where restaurant_id has no grade, meaning ungraded
    GROUP BY
        restaurant_id,
        restaurant_name,
        borough,
        cuisine,
        inspection_date,
        inspection_type,
        grade,
        grade_date
),

-- rank to find latest inspection_date
ranked AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY restaurant_id ORDER BY inspection_date DESC)  AS inspection_date_rank -- 1 = most recent
    FROM agg
),

-- grab only the latest
summary AS (
    SELECT
        restaurant_id,
        restaurant_name,
        borough,
        cuisine,
        inspection_date             AS most_recent_inspection_date,
        inspection_type             AS most_recent_inspection_type,
        grade                       AS most_recent_grade,
        grade_date                  AS most_recent_grade_date,
        total_violations,
        violations_codes,
        violation_descriptions
    FROM ranked
    WHERE inspection_date_rank = 1
)

SELECT * FROM summary