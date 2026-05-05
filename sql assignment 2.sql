select * from airlines
select * from flights

-- Write a query using a CTE to retrieve all flights with price greater than 500.
-- Use a CTE to join airlines and flights and display airline name, source, destination, and price.
WITH flight_details AS (SELECT f.flight_id,a.airline_name,f.source,f.destination,f.price FROM flights f
JOIN airlines a ON f.airline_id = a.airline_id
)
SELECT airline_name, source, destination, price
FROM flight_details;

-- 2)Write a CTE to calculate the average flight price per airline.
-- Using a CTE, find airlines whose average flight price is greater than 700.
-- Create a CTE to rank flights within each airline based on price (highest to lowest).
WITH avg_price_cte as (SELECT airline_id, AVG(price) as average_price FROM flights
GROUP BY airline_id)
SELECT airline_id, average_price
FROM avg_price_cte;

WITH avg_price_cte as (SELECT airline_id, AVG(price) as average_price
FROM flights
GROUP BY airline_id)
SELECT airline_id, average_price
FROM avg_price_cte
WHERE average_price > 700;

WITH rank_cte as (SELECT airline_id,flight_id,price,
           DENSE_RANK() OVER (PARTITION BY airline_id ORDER BY price DESC) AS price_rank
FROM flights)
SELECT airline_id, flight_id, price, price_rank
FROM rank_cte;

-- 3 Use a CTE to find the most expensive flight for each airline.
-- Write a recursive CTE to display possible flight paths starting from a given city.

WITH max_price_cte as (SELECT airline_id,flight_id,source,destination,price,
           DENSE_RANK() OVER (PARTITION BY airline_id ORDER BY price DESC) AS rnk
    FROM flights)
SELECT airline_id, flight_id, source, destination, price
FROM max_price_cte
WHERE rnk = 1;

WITH flight_paths (flight_id, airline_id, source, destination, path, level_) AS (
    
    SELECT flight_id,airline_id,source,destination,source || '  ' || destination AS path,
           1 as level_
    FROM flights
    WHERE source = 'Delhi'

    UNION ALL

    SELECT f.flight_id,f.airline_id,f.source,f.destination,fp.path || '  ' || f.destination, fp.level_ + 1
    FROM flights f
    JOIN flight_paths fp
        ON f.source = fp.destination
    WHERE fp.level_ < 5
)
SELECT * FROM flight_paths;

-- 4 Use a CTE to identify duplicate flights based on source, destination, and departure_time.
```sql
WITH dup as (SELECT source, destination, departure_time FROM flights
GROUP BY source, destination, departure_time
HAVING COUNT(*) > 1)
SELECT *FROM flights
WHERE (source, destination, departure_time) IN (
    SELECT source, destination, departure_time FROM dup);
```
--5) Write a CTE to calculate a running total of flight prices per airline ordered by departure time.
SELECT  flight_id, airline_id, price, SUM(price) over(order by departure_time) AS runningtotal
from flights
--6)Use multiple CTEs to:
-- Count total flights per airline
-- Calculate average price per airline
-- Display both results together
WITH cte1 as (SELECT airline_id, COUNT(flight_id) AS total_flights FROM flights
GROUP BY airline_id),
CTE2 AS(SELECT airline_id, AVG(price) AS avg_price FROM flights
GROUP BY airline_id)

select cte1.airline_id, cte1.total_flights, cte2.avg_price from cte1
JOIN CTE2 on cte1.airline_id=cte2.airline_id
group by cte1.airline_id, cte1.total_flights, avg_price;

select * from flights
select * from airlines

--7)Write a query using a subquery to retrieve all flights with price greater than 500.
SELECT flight_id, price FROM
(SELECT flight_id,  price FROM flights WHERE price>500)

--8)Use a subquery to display airline name, source, destination, and price by joining airlines and flights.
SELECT  * from (SElECT a.airline_name, f.source, f.destination, f.price FROM airlines a join flights f
ON a.airline_id=f.airline_id)

--9)Write a query using a subquery to calculate the average flight price per airline.
SELECT airline_id, AVG(price) AS average_price
FROM (SELECT airline_id, price FROM flights) sub
GROUP BY airline_id;

--10) Using a subquery, find airlines whose average flight price is
-- greater than 700.
select airline_id, avg(price) as avg_price from (select airline_id, price from flights)
group by airline_id
having avg(price)>700

--11)Write a query using a subquery to rank flights within each airline based on price.

SELECT airline_id, flight_id, price, price_rank
FROM (SELECT airline_id,flight_id,price,
     DENSE_RANK() OVER (PARTITION BY airline_id ORDER BY price DESC) AS price_rank FROM flights) sub;

Use a subquery to find the most expensive flight for each airline.

-- 12) Most expensive flight per airline
SELECT * FROM flights f
WHERE price = (SELECT MAX(price) FROM flights
WHERE airline_id = f.airline_id
);
--13) Write a query using subqueries to simulate flight paths starting from a given city.
SELECT f1.source,f1.destination AS stop1,f2.destination AS final_destination
FROM flights f1 JOIN flights f2
ON f1.destination = f2.source
WHERE f1.source = 'Delhi';
--14) Use a subquery to identify duplicate flights based on source, destination, and departure_time.

SELECT * FROM flights
WHERE (source, destination, departure_time) IN (
    SELECT source, destination, departure_time FROM flights
    GROUP BY source, destination, departure_time
    HAVING COUNT(*) > 1);
--15) Write a query using a subquery to calculate a running total of flight prices per airline.

SELECT airline_id,flight_id, price,(
           SELECT SUM(f2.price)
           FROM flights f2
           WHERE f2.airline_id = f1.airline_id
             AND f2.flight_id <= f1.flight_id
       ) AS running_total FROM flights f1;
--16) Use nested subqueries to:
-- Count total flights per airline
-- Calculate average price per airline
-- Display both results together

-- Nested subqueries: count + average per airline
SELECT airline_id,(SELECT COUNT(*) FROM flights f2
           WHERE f2.airline_id = f1.airline_id
       ) AS total_flights,
       (
           SELECT AVG(price)
           FROM flights f3
           WHERE f3.airline_id = f1.airline_id
       ) AS avg_price FROM flights f1
GROUP BY airline_id;