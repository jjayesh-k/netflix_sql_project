-- Netflix Project 
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix
(
	show_id VARCHAR(6),
	type VARCHAR(10), 
	title VARCHAR(150),
	director VARCHAR(250),
	casts VARCHAR(1000),
	country VARCHAR(150),
	date_added VARCHAR(50),
	release_year INT,
	rating VARCHAR(10),
	duration VARCHAR(15),
	listed_in VARCHAR(100),
	description VARCHAR(250)
);

select * from netflix;

-- Business Problems
-- 1. Count the number of Movies vs TV Shows
SELECT
	type,
	COUNT(*) as total_content
FROM netflix
GROUP BY type

-- Find the most common rating from movies and TV shows
SELECT
	type,
	rating
FROM
(
	SELECT
		type,
		rating,
		--MAX(rating)
		COUNT(*),
		RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) as ranking
	FROM netflix
	GROUP BY 1, 2
) as t1
WHERE ranking = 1


-- List all the movies released in a specific year (eg. 2020)
SELECT * FROM netflix
WHERE 
	type = 'Movie'
	AND
	release_year = 2020

-- Find the top 5 countries with the most content on Netflix
SELECT 
	UNNEST(STRING_TO_ARRAY(country, ',')) as new_country,
	COUNT(show_id) as total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5

-- Identify the longest movie
SELECT title FROM netflix
WHERE
	type = 'Movie'
	AND
	duration = (SELECT MAX(duration) FROM netflix)
ORDER BY 1 DESC
LIMIT 5


--Find the content added in the last 5 years 

SELECT * FROM netflix
WHERE
	TO_DATE(date_added, 'Month DD, YYYY')  >=  CURRENT_DATE - INTERVAL '5 years'


-- Find all the movies/shows by director 'Rajiv Chilaka'
SELECT type, director FROM netflix
WHERE director ILIKE '%Rajiv Chilaka%'

-- List all TV shows with more than 5 seasons
SELECT *
FROM netflix
WHERE
	type = 'TV Show'
	AND
	SPLIT_PART(duration, ' ', 1)::numeric > 5 

-- Count the number of content items in each genre
SELECT
	UNNEST(STRING_TO_ARRAY(listed_in, ',')),
	COUNT(show_id) as total_count
FROM netflix 
GROUP BY 1

-- Find each year and the avg number of content released by India on netflix return top 5 year with highest avg content release 
SELECT 
	EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) as year,
	COUNT(*),
	ROUND(COUNT(*)::numeric /(SELECT COUNT(*) FROM netflix WHERE country = 'India')::numeric * 100, 2) as avg_content_per_tear
FROM netflix
WHERE country = 'India'
GROUP BY 1

--List all the movies that are documentries

SELECT * FROM netflix
WHERE listed_in ILIKE '%documentaries%'

--Find all content without a director
SELECT * FROM netflix 
WHERE director IS NULL

-- Find how many  movies actor 'Ryan Reynolds' appeared in last 10 years
SELECT * FROM netflix
WHERE casts ILIKE '%Ryan Reynolds%'
AND release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10

-- Top 10 actors who have appeared in the highest no. of films produced in india
SELECT 
	UNNEST(STRING_TO_ARRAY(casts, ',')) as actors,
	COUNT(*) as total_count
FROM netflix
WHERE country ILIKE '%india%'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10

--Categorize the content based on the presence on the keywords 'kill' and 'violence' in the description field. Label content containing these keywords
-- as 'Bad' and all other content as 'Good'. Count how many items fall into each category

WITH new_table
AS
(
SELECT *,
	CASE
	WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad_Content'
	ELSE 'Good_Conetent'
	END category
FROM netflix
)
SELECT 
	category,
	COUNT(*) as total_content
FROM new_table
GROUP BY 1