-- ============================================================
-- Домашнє завдання: Вкладені запити та функції в MySQL
-- ============================================================

USE northwind;


-- ------------------------------------------------------------
-- Завдання 1
-- Відобразити таблицю order_details + поле customer_id
-- з таблиці orders за допомогою вкладеного запиту в SELECT
-- (orders.id = order_details.order_id)
-- ------------------------------------------------------------

SELECT
    od.*,
    (SELECT o.customer_id
     FROM orders o
     WHERE o.id = od.order_id) AS customer_id
FROM order_details od;


-- ------------------------------------------------------------
-- Завдання 2
-- Відфільтрувати order_details так, щоб відповідний запис
-- з таблиці orders мав shipper_id = 3
-- Вкладений запит в операторі WHERE
-- ------------------------------------------------------------

SELECT *
FROM order_details od
WHERE od.order_id IN (
    SELECT o.id
    FROM orders o
    WHERE o.shipper_id = 3
);


-- ------------------------------------------------------------
-- Завдання 3
-- Вкладений запит у FROM: обрати рядки з quantity > 10,
-- потім знайти середнє значення quantity, групувати за order_id
-- ------------------------------------------------------------

SELECT
    order_id,
    AVG(quantity) AS avg_quantity
FROM (
    SELECT order_id, quantity
    FROM order_details
    WHERE quantity > 10
) AS filtered
GROUP BY order_id;


-- ------------------------------------------------------------
-- Завдання 4
-- Те саме, що завдання 3, але через оператор WITH (CTE)
-- Потребує MySQL 8.0+
-- ------------------------------------------------------------

WITH temp AS (
    SELECT order_id, quantity
    FROM order_details
    WHERE quantity > 10
)
SELECT
    order_id,
    AVG(quantity) AS avg_quantity
FROM temp
GROUP BY order_id;


-- ------------------------------------------------------------
-- Завдання 5
-- Створити функцію divide_values(a FLOAT, b FLOAT) -> FLOAT,
-- яка ділить перший параметр на другий.
-- Застосувати до поля quantity таблиці order_details.
-- ------------------------------------------------------------

DROP FUNCTION IF EXISTS divide_values;

DELIMITER //
CREATE FUNCTION divide_values(a FLOAT, b FLOAT)
RETURNS FLOAT
DETERMINISTIC
BEGIN
    RETURN a / b;
END //
DELIMITER ;

-- Застосування функції: ділимо quantity на 3
SELECT
    od.id,
    od.order_id,
    od.product_id,
    od.quantity,
    divide_values(od.quantity, 3) AS quantity_divided
FROM order_details od;
