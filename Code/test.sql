-- SECTION 1: CORE CREATE SCHEMA & CREATE TABLE
-- 1. Create all required schemas
CREATE SCHEMA IF NOT EXISTS artdb;
CREATE SCHEMA IF NOT EXISTS sales_data;
CREATE SCHEMA IF NOT EXISTS archive_data;
CREATE SCHEMA IF NOT EXISTS analytics;


-- 2. Create artdb.artists table
CREATE TABLE IF NOT EXISTS artdb.artists (
    artist_id INT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    middle_names VARCHAR(100), -- TEMPORARILY included for successful CSV import (will be dropped in Section 2)
    last_name VARCHAR(100),
    nationality VARCHAR(100),
    style VARCHAR(100),
    birth INT,
    death INT
);

-- 3. Create artdb.museums table
CREATE TABLE IF NOT EXISTS artdb.museums (
    museum_id INT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    postal VARCHAR(20),
    country VARCHAR(100),
    phone VARCHAR(50),
    url VARCHAR(255)
);

-- 4. Create artdb.works table
CREATE TABLE IF NOT EXISTS artdb.works (
    work_id INT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    artist_id INT REFERENCES artdb.artists(artist_id),
    style VARCHAR(100),
    museum_id INT REFERENCES artdb.museums(museum_id)
);

-- 5. Create artdb.museum_hours table
CREATE TABLE IF NOT EXISTS artdb.museum_hours (
    museum_id INT REFERENCES artdb.museums(museum_id),
    day VARCHAR(10) NOT NULL,
    open TIME,
    close TIME,
    PRIMARY KEY (museum_id, day)
);

-- 6. Create sales_data.product_size table
CREATE TABLE IF NOT EXISTS sales_data.product_size (
    work_id INT REFERENCES artdb.works(work_id),
    size_id VARCHAR(50) NOT NULL,
    sale_price INT,
    regular_price INT,
    PRIMARY KEY (work_id, size_id)
);

-- 7. Create analytics.top_artists table
CREATE TABLE IF NOT EXISTS analytics.top_artists (
    artist_id INT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    total_works INT
);

-- 8. Create archive_data.artists_pre_1600 table
CREATE TABLE archive_data.artists_pre_1600 AS
SELECT *
FROM artdb.artists
WHERE birth < 1600;

-- SECTION 2: ALTERING TABLES
-- 1. Add a column era VARCHAR(50) to the artist table.
ALTER TABLE artdb.artists
ADD COLUMN era VARCHAR(50);

-- 2. Drop the middle_names column from artist
ALTER TABLE artdb.artists
DROP COLUMN middle_names;

-- 3. Rename column style in work to art_style.
ALTER TABLE artdb.works
RENAME COLUMN style TO art_style;

-- 4. Add a column established_year INT to the museum table.
ALTER TABLE artdb.museums
ADD COLUMN established_year INT;

-- 5. Modify column sale_price in product_size to NUMERIC(12,2).
ALTER TABLE sales_data.product_size
ALTER COLUMN sale_price TYPE NUMERIC(12, 2);

-- 6. Remove column phone from museum.
ALTER TABLE artdb.museums
DROP COLUMN phone;

-- 7. Add a column is_open_weekends BOOLEAN to museum_hours.
ALTER TABLE artdb.museum_hours
ADD COLUMN is_open_weekends BOOLEAN;

-- SECTION 3: SELECT Basics
-- 1. Select all columns from the artist table.
SELECT * FROM artdb.artists;

-- 2. Retrieve the first 10 rows of work.
SELECT * FROM artdb.works LIMIT 10;

-- 3. Show only full_name and nationality from artist.
SELECT full_name, nationality FROM artdb.artists;

-- 4. Select the name and city of all museums.
SELECT name, city FROM artdb.museums;

-- 5. List all distinct styles of artwork. (Using the renamed column art_style)
SELECT DISTINCT art_style FROM artdb.works;

-- 6. List all distinct countries of artists.
SELECT DISTINCT nationality FROM artdb.artists;

-- 7. Calculate the difference between regular_price and sale_price in product_size.
SELECT regular_price - sale_price AS price_difference
FROM sales_data.product_size;

-- 8. Display the artist's full name concatenated with their nationality.
SELECT full_name || ' (' || nationality || ')' AS artist_with_nationality
FROM artdb.artists;

-- 9. Find all works where art_style is 'Impressionist'.
SELECT work_id, name, art_style FROM artdb.works WHERE art_style = 'Impressionist';

-- 10. Find artists born after 1800.
SELECT full_name, birth FROM artdb.artists WHERE birth > 1800;

-- 11. Show works with the art_style 'Baroque' and museum_id 34.
SELECT name, art_style, museum_id
FROM artdb.works
WHERE art_style = 'Baroque' AND museum_id = 34;

-- 12. List artists who are either 'French' or 'Italian'.
SELECT full_name, nationality
FROM artdb.artists
WHERE nationality = 'French' OR nationality = 'Italian';

-- 13. Find works that are not in museum_id 30.
SELECT name, museum_id
FROM artdb.works
WHERE museum_id <> 30;

-- 14. Get museums in 'New York' or 'London'.
SELECT name, city
FROM artdb.museums
WHERE city IN ('New York', 'London');

-- 15. Select artists whose full_name starts with 'P'.
SELECT full_name FROM artdb.artists WHERE full_name LIKE 'P%';

-- 16. Find works whose name contains the word 'Life'.
SELECT name FROM artdb.works WHERE name LIKE '%Life%';

-- 17. List artists whose birth year is between 1700 and 1800 (inclusive).
SELECT full_name, birth FROM artdb.artists WHERE birth BETWEEN 1700 AND 1800;

-- 18. Get artworks with sale_price less than 100.
SELECT DISTINCT work_id
FROM sales_data.product_size
WHERE sale_price < 100;

-- 19. Show artists whose death year is NULL
SELECT full_name FROM artdb.artists WHERE death IS NULL;

-- 20. Select works with artist_id 500, 501, or 502.
SELECT name, artist_id
FROM artdb.works
WHERE artist_id IN (500, 501, 502);

-- 21. Update the style of work 'The Starry Night' to 'Post-Impressionism'.
UPDATE artdb.works
SET art_style = 'Post-Impressionism'
WHERE name = 'The Starry Night';

-- 22. Delete all artists whose nationality is 'Russian'.
DELETE FROM artdb.artists
WHERE nationality = 'Russian';

-- 23. Update the sale_price for all works by artist_id 500, increasing it by 10%.
UPDATE sales_data.product_size
SET sale_price = sale_price * 1.10
WHERE work_id IN (SELECT work_id FROM artdb.works WHERE artist_id = 500);

-- 24. Set the is_open_weekends column in museum_hours to TRUE for all museums that are open on 'Sunday'.
UPDATE artdb.museum_hours
SET is_open_weekends = TRUE
WHERE day = 'Sunday';

-- 25. Delete all works that do not have an associated museum_id (NULL in museum_id).
DELETE FROM artdb.works
WHERE museum_id IS NULL;

-- 26. Count the total number of artists.
SELECT COUNT(artist_id) AS total_artists FROM artdb.artists;

-- 27. Find the maximum sale_price in product_size.
SELECT MAX(sale_price) AS max_sale_price FROM sales_data.product_size;

-- 28. Calculate the average birth year of all artists.
SELECT AVG(birth) AS average_birth_year FROM artdb.artists;

-- 29. Sum the total number of works in the works table.
SELECT COUNT(work_id) AS total_works FROM artdb.works;

-- 30. Find the minimum regular_price for each size_id.
SELECT size_id, MIN(regular_price) AS min_regular_price
FROM sales_data.product_size
GROUP BY size_id;

-- 31. Count how many artworks have 'Portrait' as their subject 
SELECT COUNT(work_id) AS total_portraits
FROM artdb.works
WHERE name ILIKE '%Portrait%'; -- ILIKE is case-insensitive in PostgreSQL

-- 32. Find how many works belong to each art_style.
SELECT art_style, COUNT(work_id) AS works_count
FROM artdb.works
GROUP BY art_style
ORDER BY works_count DESC;

-- 33. Show nationalities with more than 50 artists.
SELECT nationality, COUNT(artist_id) AS artist_count
FROM artdb.artists
GROUP BY nationality
HAVING COUNT(artist_id) > 50
ORDER BY artist_count DESC;

-- 34. Show museums that house more than 200 works.
SELECT museum_id, COUNT(work_id) AS works_count
FROM artdb.works
GROUP BY museum_id
HAVING COUNT(work_id) > 200;

-- 35. List art styles that have an average price greater than 50,000.
SELECT w.art_style, AVG(ps.sale_price) AS avg_sale_price
FROM artdb.works w
JOIN sales_data.product_size ps ON w.work_id = ps.work_id
GROUP BY w.art_style
HAVING AVG(ps.sale_price) > 50000
ORDER BY avg_sale_price DESC;

-- 36. Find all subject types that appear in more than 1,000 works.
-- NOTE: Since 'subject types' column does not exist, we will group by the first word of the 'name' (a common proxy).
SELECT SPLIT_PART(name, ' ', 1) AS first_word_subject, COUNT(work_id) AS works_count
FROM artdb.works
GROUP BY first_word_subject
HAVING COUNT(work_id) > 1000
ORDER BY works_count DESC;

-- 37. Show nationalities that have more than 5 Impressionist artists.
SELECT nationality, COUNT(artist_id) AS impressionist_count
FROM artdb.artists
WHERE style = 'Impressionist'
GROUP BY nationality
HAVING COUNT(artist_id) > 5
ORDER BY impressionist_count DESC;

-- 38. Find cities that host more than 2 museums.
SELECT city, COUNT(museum_id) AS museum_count
FROM artdb.museums
GROUP BY city
HAVING COUNT(museum_id) > 2
ORDER BY museum_count DESC;

-- 39. Show each artwork with its artist’s full name (work JOIN artist).
SELECT w.name AS artwork_name, a.full_name AS artist_name
FROM artdb.works w
JOIN artdb.artists a ON w.artist_id = a.artist_id;

-- 40. Show each work with its museum name (work JOIN museum).
SELECT w.name AS artwork_name, m.name AS museum_name
FROM artdb.works w
JOIN artdb.museums m ON w.museum_id = m.museum_id;

-- 41. Get artworks, their artist’s nationality, and museum city (work JOIN artist JOIN museum).
SELECT w.name AS artwork_name, a.nationality, m.city AS museum_city
FROM artdb.works w
JOIN artdb.artists a ON w.artist_id = a.artist_id
JOIN artdb.museums m ON w.museum_id = m.museum_id;

-- 42. Show all works with size details (work JOIN product_size).
SELECT w.name AS artwork_name, ps.size_id, ps.sale_price, ps.regular_price
FROM artdb.works w
JOIN sales_data.product_size ps ON w.work_id = ps.work_id;

-- 43. List all museums and their open/close times (museum JOIN museum_hours).
SELECT m.name AS museum_name, mh.day, mh.open, mh.close
FROM artdb.museums m
JOIN artdb.museum_hours mh ON m.museum_id = mh.museum_id
ORDER BY museum_name, mh.day;

-- 44. Find artworks that do not have image links (LEFT JOIN imagelink).
-- NOTE: Assuming a placeholder table named 'artdb.imagelink' exists for demonstration.
CREATE TABLE IF NOT EXISTS artdb.imagelink (work_id INT PRIMARY KEY, image_url VARCHAR(255));

SELECT w.name AS artwork_name, w.work_id
FROM artdb.works w
LEFT JOIN artdb.imagelink il ON w.work_id = il.work_id
WHERE il.image_url IS NULL;

-- 45. Show all artists and the number of works they created (LEFT JOIN + GROUP BY).
SELECT a.full_name, COUNT(w.work_id) AS total_works_created
FROM artdb.artists a
LEFT JOIN artdb.works w ON a.artist_id = w.artist_id
GROUP BY a.full_name
ORDER BY total_works_created DESC;

-- 46. Find all artists who created more works than the average artist.
SELECT a.full_name, COUNT(w.work_id) AS works_count
FROM artdb.artists a
JOIN artdb.works w ON a.artist_id = w.artist_id
GROUP BY a.artist_id, a.full_name
HAVING COUNT(w.work_id) > (
    -- Subquery: Calculate the average number of works per artist
    SELECT AVG(works_count)
    FROM (
        SELECT COUNT(work_id) AS works_count
        FROM artdb.works
        GROUP BY artist_id
    ) AS artist_work_counts
);

-- 47. Get the most expensive artwork in the database (based on max sale_price).
SELECT w.name AS artwork_name, ps.sale_price
FROM artdb.works w
JOIN sales_data.product_size ps ON w.work_id = ps.work_id
WHERE ps.sale_price = (
    -- Subquery: Find the overall maximum sale price
    SELECT MAX(sale_price) FROM sales_data.product_size
)
LIMIT 1;

-- 48. Show all artists whose birth year is earlier than the average birth year.
SELECT full_name, birth
FROM artdb.artists
WHERE birth < (
    -- Subquery: Calculate the average birth year
    SELECT AVG(birth) FROM artdb.artists WHERE birth IS NOT NULL
)
ORDER BY birth DESC;

-- 49. Find all museums that have at least one Impressionist work.
SELECT name, city
FROM artdb.museums
WHERE museum_id IN (
    -- Subquery: Find museum_ids that hold Impressionist works
    SELECT DISTINCT museum_id
    FROM artdb.works
    WHERE art_style = 'Impressionist'
);

-- 50. List artworks whose sale price is above the average sale price.
SELECT w.name AS artwork_name, ps.sale_price
FROM artdb.works w
JOIN sales_data.product_size ps ON w.work_id = ps.work_id
WHERE ps.sale_price > (
    -- Subquery: Calculate the average sale price
    SELECT AVG(sale_price) FROM sales_data.product_size
);

-- 51. Find artists who have no recorded death year.
SELECT full_name
FROM artdb.artists
WHERE artist_id IN (
    -- Subquery: Find artist_ids where death is NULL
    SELECT artist_id
    FROM artdb.artists
    WHERE death IS NULL
);

-- 52. Get the museum that holds the maximum number of works.
SELECT m.name AS museum_name, works_count
FROM artdb.museums m
JOIN (
    -- Subquery: Find the museum_id with the highest count of works
    SELECT museum_id, COUNT(work_id) AS works_count
    FROM artdb.works
    GROUP BY museum_id
    ORDER BY works_count DESC
    LIMIT 1
) AS max_works ON m.museum_id = max_works.museum_id;

-- 53. Find all artworks that share the same style as "Still Life with Flowers and a Watch".
SELECT name, art_style
FROM artdb.works
WHERE art_style = (
    -- Subquery: Find the style of the target artwork
    SELECT art_style
    FROM artdb.works
    WHERE name = 'Still Life with Flowers and a Watch'
) AND name <> 'Still Life with Flowers and a Watch';