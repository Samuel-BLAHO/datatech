SELECT
    m.movie_id,
    m.title,
    m.release_year,
    COUNT(*) AS  rating_count,
    ROUND (AVG(r.rating), 2) AS rating_average
FROM {{ref(fact_ratings)}} r
JOIN {{ref(dim_movie)}} m ON m.movie_id = r.movie_id
