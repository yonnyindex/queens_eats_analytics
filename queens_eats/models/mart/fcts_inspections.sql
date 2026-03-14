-- Model: facts_inspections
-- Description: Fact table for restaurants and their most recent inspection details
-- Grain: One row per restaurant_id
-- Source: int_restaurant_grades_summary

{{ config(
    tags = ['mart']
)}}

WITH facts AS (
    SELECT
        restaurant_id,
        most_recent_inspection_date,
        most_recent_inspection_type,
        most_recent_grade,
        most_recent_grade_date,
        total_violations,
        violations_codes,
        violation_descriptions,
        CASE 
            WHEN most_recent_grade = 'A' THEN 'Excellent'
            WHEN most_recent_grade = 'B' THEN 'Good'
            WHEN most_recent_grade = 'C' THEN 'Passed'
            WHEN most_recent_grade = 'N' THEN 'Not Yet Graded'
            WHEN most_recent_grade IN('Z','P') THEN 'Pending'
            WHEN most_recent_grade IS NULL THEN 'Ungraded'
        END AS grade_category,
        CURRENT_DATE - most_recent_inspection_date AS days_since_last_inspection,
        CASE 
            WHEN most_recent_grade IN('A','B','C','N') THEN False
            ELSE True
            END AS is_grade_pending
    FROM {{ ref('int_restaurant_grades_summary') }}
)

SELECT * FROM facts