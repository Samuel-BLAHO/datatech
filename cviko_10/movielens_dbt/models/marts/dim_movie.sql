SELECT m.movie_id,m.title,m.release_year,g.genre_name
FROM {{ ref('stg_movies') }} m
    LEFT JOIN {{ ref('stg_genres') }} g ON g.genre_id = m.genre_id