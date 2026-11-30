\set ON_ERROR_STOP on \encoding UTF8;

CREATE SCHEMA IF NOT EXISTS gold;

--"id","age","gender","occupation_id","zip_code"
CREATE TABLE IF NOT EXISTS gold.dim_users(
    user_id INT PRIMARY KEY, 
    gender CHAR(1) NOT NULL,
    zip_code VARCHAR(10) NOT NULL,
    age_group VARCHAR(20) NOT NULL,   
    occupation VARCHAR(50) NOT NULL
   
);

--"id","title","release_year"
CREATE TABLE IF NOT EXISTS gold.dim_movie(
    movie_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year INT,
    genre_name VARCHAR(200) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_date(
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_time(
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL UNIQUE,
    second INT NOT NULL,
    minute INT NOT NULL,
    hour INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

CREATE TABLE gold.fact_rating(
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL REFERENCES gold.dim_users(user_id),
    movie_id INT NOT NULL REFERENCES gold.dim_movie(movie_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    time_id INT NOT NULL REFERENCES gold.dim_time(time_id),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 1 AND 5),
    rating_count INT NOT NULL , 
    rating_percentage INT NOT NULL
);

CREATE INDEX ON gold.fact_rating(user_id);
CREATE INDEX ON gold.fact_rating(movie_id);
CREATE INDEX ON gold.fact_rating(date_id);
CREATE INDEX ON gold.fact_rating(time_id);

BEGIN;

TRUNCATE gold.fact_rating,
gold.dim_users,
gold.dim_movie,
gold.dim_date,
gold.dim_time;

INSERT INTO gold.dim_user(
    user_id,
    gender,
    zip_code,
    age_group,
    occupation
)
SELECT u.user_id, u.gender, u.zip_code, a.age_group, o.ocupation
FROM silver.stg_users u
    LEFT JOIN silver.stg_age_group a ON a.age_group_id=u.age
    LEFT JOIN silver.stg_occupations o ON o.occupation_id = u.occupation_id
ORDER BY u.user_id;

INSERT INTO gold.dim_movie(
    movie_id,
    title,
    release_year,
    genre_name
)
SELECT m.movie_id,m.title,m.release_year,g.genre_name
FROM silver.stg_movies m
    LEFT JOIN silver.stg_genres g ON g.genre_id = m.genre_id
ORDER BY m.movie_id;

INSERT INTO gold.dim_date (
    date_id,
    rated_at,
    day,
    month,
    year,
    day_of_week,
    day_name,
    week,
    month_name,
    quarter
)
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
    FROM silver.stg_ratings
    WHERE rated_at IS NOT NULL
) dates
ORDER BY rated_at;

INSERT INTO gold.dim_time (
    time_id,
    rated_time,
    second,
    minute,
    hour,
    time_of_day
)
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
    FROM silver.stg_ratings
    WHERE rated_at IS NOT NULL
) times
ORDER BY rated_at;
COMMIT;