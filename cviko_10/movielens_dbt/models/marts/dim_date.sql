SELECT
    ROW_NUMBER() OVER (ORDER BY rated_at::DATE)::INT AS date_id,
    rated_at::DATE,
    EXTRACT(DAY FROM rated_at)::INT,
    EXTRACT(MONTH FROM rated_at)::INT,
    EXTRACT(YEAR FROM rated_at)::INT,
    EXTRACT(ISODOW FROM rated_at)::INT,
    TRIM(TO_CHAR(rated_at::DATE, 'Day')),
    EXTRACT(WEEK FROM rated_at)::INT,
    TRIM(TO_CHAR(rated_at::DATE, 'Month')),
    EXTRACT(QUARTER FROM rated_at)::INT
FROM (
    SELECT DISTINCT rated_at::DATE AS rated_at
    FROM {{ ref('stg_ratings')}}
    WHERE rated_at IS NOT NULL
) dates