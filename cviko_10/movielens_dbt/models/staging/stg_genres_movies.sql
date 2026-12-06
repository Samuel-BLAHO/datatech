SELECT
    TRIM(id)::INT AS genres_movies_id,
    TRIM(genre_id)::INT AS genre_id,
    TRIM(movie_id)::INT AS movie_id
FROM bronze.genres_movies;