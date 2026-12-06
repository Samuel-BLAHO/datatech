SELECT
    u.age_group,
    COUNT(*) AS  rating_count,
    ROUND (AVG(r.rating), 2) AS rating_average
FROM {{ref(fact_ratings)}} r
JOIN {{ref(dim_user)}} u ON u.user_id = r.user_id
GROUP BY u.age_group