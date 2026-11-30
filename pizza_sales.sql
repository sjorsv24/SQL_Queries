-- Openbare Dataset Maven, pizza sales) van een fictieve pizza winkel
-- SQL queries waarin veel joins voorkomen

--which pizzas are sold the most?


SELECT details.pizza_id, SUM(details.quantity) AS top_pizzas_sold
FROM orders
INNER JOIN order_details as details ON 
orders.order_id = details.order_id
GROUP BY details.pizza_id
ORDER BY top_pizzas_sold DESC

-- which pizzas are most sold grouped by size?
-- s

SELECT 
d.pizza_id,
SUM(d.quantity) AS total_pizzas_sold,
ROUND(SUM(d.quantity * p.price), 0) AS total_reveneu
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
WHERE p.size = 'S'
GROUP BY d.pizza_id
ORDER BY total_pizzas_sold DESC, 
total_reveneu DESC

which pizzas are sold most and what is the total revenue per pizza (excluding size)?

SELECT 
t.name,
SUM(d.quantity) AS total_pizzas_sold,
ROUND(SUM(d.quantity * p.price), 0) AS total_revenue
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
INNER JOIN pizza_types t
ON p.pizza_type_id = t.pizza_type_id
GROUP BY t.name
ORDER BY total_pizzas_sold DESC, 
total_revenue DESC

--which pizzas (including size) are sold the most in the 2nd quarter?

SELECT 
d.pizza_id,
SUM(d.quantity) AS total_pizzas_sold,
ROUND(SUM(d.quantity * p.price), 0) AS total_revenue
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
WHERE o.date BETWEEN '2015-04-01' AND '2015-06-30'
GROUP BY d.pizza_id
ORDER BY total_pizzas_sold DESC, 
total_revenue DESC

-- which L pizzas are sold the most?
SELECT 
t.name,
SUM(d.quantity) AS total_pizzas_sold,
ROUND(SUM(d.quantity * p.price), 0) AS total_revenue
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
INNER JOIN pizza_types t
ON p.pizza_type_id = t.pizza_type_id
WHERE p.size = 'L'
GROUP BY t.name
ORDER BY total_pizzas_sold DESC, 
total_revenue DESC

/* what are the top 5 ingredients needed
to make pizza? */

SELECT 
t.ingredients,
COUNT(*) as ingredient_quantity
FROM order_details d
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
INNER JOIN pizza_types t
ON p.pizza_type_id = t.pizza_type_id
GROUP BY t.ingredients
ORDER BY ingredient_quantity DESC 
LIMIT 5 

-- totale Reveneu
SELECT SUM(d.quantity * p.price) AS revenue
FROM orders as o
INNER JOIN order_details as d
ON o.order_id = d.order_id
INNER JOIN pizzas as p
ON d.pizza_id = p.pizza_id



-- What was the reveneu in may?
SELECT SUM(d.quantity * p.price) AS may_revenue
FROM orders as o
INNER JOIN order_details as d
ON o.order_id = d.order_id
INNER JOIN pizzas as p
ON d.pizza_id = p.pizza_id
WHERE o.date BETWEEN '2015-05-01' AND '2015-05-31'


-- Which months had more reveneu than may?
SELECT EXTRACT (MONTH FROM o.date) AS maand,
SUM(d.quantity * p.price) AS month_revenue
FROM orders as o
INNER JOIN order_details as d
ON o.order_id = d.order_id
INNER JOIN pizzas as p
ON d.pizza_id = p.pizza_id
GROUP BY EXTRACT (MONTH FROM o.date)
HAVING SUM(d.quantity * p.price) >

(SELECT SUM(d.quantity * p.price) AS may_revenue
FROM orders as o
INNER JOIN order_details as d
ON o.order_id = d.order_id
INNER JOIN pizzas as p
ON d.pizza_id = p.pizza_id
WHERE o.date BETWEEN '2015-05-01' AND '2015-05-31')


-- Reveneu per pizza per category

SELECT t.category AS category_pizza,
ROUND(SUM(d.quantity * p.price), 0) AS revenue
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
INNER JOIN pizza_types t
ON p.pizza_type_id = t.pizza_type_id
GROUP BY t.category
ORDER BY SUM(d.quantity * p.price) DESC

/* 1. Producten & Menu Optimalisatie (Aangepast op jouw data)
Cross-selling / Pizza-combinaties ("Market Basket Analysis"):

Welke pizza's worden het vaakst samen in één bestelling gekocht?*/


SELECT o.pizza_id AS pizza_one,
p.pizza_id AS pizza_two,
COUNT (*) aantal_keer_samen
FROM order_details o
JOIN order_details p
ON o.order_id = p.order_id
AND o.pizza_id < p.pizza_id
GROUP BY pizza_one, pizza_two
ORDER BY COUNT (*) DESC


-- REVENEU BETWEEN 12 AND 14

SELECT 
d.pizza_id,
SUM(d.quantity) AS total_pizzas_sold,
ROUND(SUM(d.quantity * p.price), 0) AS total_revenue
FROM orders o
INNER JOIN order_details d
ON o.order_id = d.order_id
INNER JOIN pizzas p
ON d.pizza_id = p.pizza_id
WHERE o.time BETWEEN '12:00:00' AND '14:00:00'
GROUP BY d.pizza_id
ORDER BY total_pizzas_sold DESC;
