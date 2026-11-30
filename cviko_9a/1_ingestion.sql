-- Active: 1790616889982@@127.0.0.1@5432@movielens_elt4
--CREATE DATABASE MOVIELENS_ELT4;

CREATE SCHEMA IF NOT EXISTS bronze;
\set ON_ERROR_STOP on \encoding UTF8;

CREATE TABLE IF NOT EXISTS bronze.ratings(
    id TEXT,
    user_id TEXT,
    movie_id TEXT,
    rating TEXT,
    rated_at TEXT,
    _source_file TEXT DEFAULT 'ratings.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.users(
    id TEXT,
    age TEXT,
    gender TEXT,
    occupation TEXT,
    zip_code TEXT,
    _source_file TEXT DEFAULT 'users.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.age_group(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT 'age_group.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.occupations(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT 'occupations.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.movies(
    id TEXT,
    title TEXT,
    release_year TEXT,
    _source_file TEXT DEFAULT 'movies.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.genres(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT 'genres.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.genres_movies(
    id TEXT,
    movie_id TEXT,
    genre_id TEXT,
    _source_file TEXT DEFAULT 'genres_movies.csv',
    _loaded_at TIMESTAMP DEFAULT now()
);

BEGIN;


TRUNCATE TABLE ratings;
bronze.users,
bronze.age_group,
bronze.occupation,
bronze.movies,
bronze.genres,
bronze.genres_movies;
\COPY bronze.occupations (id,name)  FROM 'MovieLens/occupations.csv'  WITH (FORMAT CSV, HEADER TRUE);
\COPY bronze.age_group (id,name)  FROM 'MovieLens/age_group.csv'  WITH (FORMAT CSV, HEADER TRUE);

\COPY bronze.users (id,age,gender,occupation,zip_code)  FROM 'MovieLens/users.csv'  WITH (FORMAT CSV, HEADER TRUE);
\COPY bronze.movies (id,title,release_year)  FROM 'MovieLens/movies.csv'  WITH (FORMAT CSV, HEADER TRUE);
\COPY bronze.genres (id,name)  FROM 'MovieLens/genres.csv'  WITH (FORMAT CSV, HEADER TRUE);
\COPY bronze.genres_movies (id,movie_id,genre_id)  FROM 'MovieLens/genres_movies.csv'  WITH (FORMAT CSV, HEADER TRUE);
\COPY bronze.ratings (id,user_id,movie_id,rating,rated_at)  FROM 'MovieLens/ratings.csv'  WITH (FORMAT CSV, HEADER TRUE);

COMMIT;
