SELECT
    ROW_NUMBER() OVER (ORDER BY rated_at::TIME)::INT AS time_id,
    rated_at::TIME,
    EXTRACT(SECOND FROM rated_at)::INT,
    EXTRACT(MINUTE FROM rated_at)::INT,
    EXTRACT(HOUR FROM rated_at)::INT,
    CASE
        WHEN EXTRACT(HOUR FROM rated_at) < 6 THEN 'Night'
        WHEN EXTRACT(HOUR FROM rated_at) < 12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM rated_at) < 18 THEN 'Afternoon'
        ELSE 'Evening'
    END
FROM (
    SELECT DISTINCT rated_at::TIME AS rated_at
    FROM {{ref('stg_ratings')}}
    WHERE rated_at IS NOT NULL
) times