--
-- Table structure for table `actor`
--

CREATE TABLE actor (
    actor_id INTEGER GENERATED ALWAYS AS IDENTITY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT actor_pkey PRIMARY KEY (actor_id)
);

--
-- Table structure for table `country`
--

CREATE TABLE country (
    country_id INTEGER GENERATED ALWAYS AS IDENTITY,
    country VARCHAR(50) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT country_pkey PRIMARY KEY (country_id)
);

--
-- Table structure for table `city`
--

CREATE TABLE city (
    city_id INTEGER GENERATED ALWAYS AS IDENTITY,
    city VARCHAR(50) NOT NULL,
    country_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT city_pkey PRIMARY KEY (city_id),
    CONSTRAINT fk_city_country FOREIGN KEY (country_id) REFERENCES country (country_id)
);

--
-- Table structure for table `address`
--

CREATE TABLE address (
    address_id INTEGER GENERATED ALWAYS AS IDENTITY,
    address VARCHAR(50) NOT NULL,
    address2 VARCHAR(50),
    district VARCHAR(20) NOT NULL,
    city_id INTEGER NOT NULL,
    postal_code VARCHAR(10),
    phone VARCHAR(20) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT address_pkey PRIMARY KEY (address_id),
    CONSTRAINT fk_address_city FOREIGN KEY (city_id) REFERENCES city (city_id)
);

--
-- Table structure for table `category`
--

CREATE TABLE category (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY,
    name VARCHAR(25) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT category_pkey PRIMARY KEY (category_id)
);

--
-- Table structure for table `language`
--

CREATE TABLE language (
    language_id INTEGER GENERATED ALWAYS AS IDENTITY,
    name CHAR(20) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT language_pkey PRIMARY KEY (language_id)
);

--
-- Table structure for table `film`
--

CREATE TABLE film (
    film_id INTEGER GENERATED ALWAYS AS IDENTITY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    release_year INTEGER CHECK (release_year >= 1901 AND release_year <= 2155),
    language_id INTEGER NOT NULL,
    original_language_id INTEGER,
    rental_duration SMALLINT DEFAULT 3 NOT NULL,
    rental_rate DECIMAL(4,2) DEFAULT 4.99 NOT NULL,
    length SMALLINT,
    replacement_cost DECIMAL(5,2) DEFAULT 19.99 NOT NULL,
    -- ENUM substituído por CHECK
    rating VARCHAR(10) DEFAULT 'G' CHECK (rating IN ('G','PG','PG-13','R','NC-17')),
    -- SET substituído por VARCHAR (o MonetDB não possui tipo SET)
    special_features VARCHAR(255), 
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT film_pkey PRIMARY KEY (film_id),
    CONSTRAINT fk_film_language FOREIGN KEY (language_id) REFERENCES language (language_id),
    CONSTRAINT fk_film_language_orig FOREIGN KEY (original_language_id) REFERENCES language (language_id)
);

--
-- Table structure for table `customer`
--

CREATE TABLE customer (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY,
    store_id INTEGER NOT NULL,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    email VARCHAR(50),
    address_id INTEGER NOT NULL,
    active BOOLEAN DEFAULT TRUE NOT NULL,
    create_date TIMESTAMP NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT customer_pkey PRIMARY KEY (customer_id),
    CONSTRAINT fk_customer_address FOREIGN KEY (address_id) REFERENCES address (address_id)
);

--
-- Table structure for table `film_actor`
--

CREATE TABLE film_actor (
    actor_id INTEGER NOT NULL,
    film_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT film_actor_pkey PRIMARY KEY (actor_id, film_id),
    CONSTRAINT fk_film_actor_actor FOREIGN KEY (actor_id) REFERENCES actor (actor_id),
    CONSTRAINT fk_film_actor_film FOREIGN KEY (film_id) REFERENCES film (film_id)
);

--
-- Table structure for table `film_category`
--

CREATE TABLE film_category (
    film_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT film_category_pkey PRIMARY KEY (film_id, category_id),
    CONSTRAINT fk_film_category_film FOREIGN KEY (film_id) REFERENCES film (film_id),
    CONSTRAINT fk_film_category_category FOREIGN KEY (category_id) REFERENCES category (category_id)
);

--
-- Table structure for table `inventory`
--

CREATE TABLE inventory (
    inventory_id INTEGER GENERATED ALWAYS AS IDENTITY,
    film_id INTEGER NOT NULL,
    store_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT inventory_pkey PRIMARY KEY (inventory_id),
    CONSTRAINT fk_inventory_film FOREIGN KEY (film_id) REFERENCES film (film_id)
);

--
-- Table structure for table `film_text`
--

CREATE TABLE film_text (
    film_id INTEGER PRIMARY KEY,
    title VARCHAR(255),
    description TEXT
);

--
-- Triggers for loading film_text from film
--

-- Trigger de Inserção
CREATE TRIGGER ins_film_text
    AFTER INSERT ON film
    REFERENCING NEW ROW AS new_row
    FOR EACH ROW
    INSERT INTO film_text (film_id, title, description)
    VALUES (new_row.film_id, new_row.title, new_row.description);

-- Trigger de Atualização
CREATE TRIGGER upd_film_text
    AFTER UPDATE ON film
    REFERENCING OLD TABLE AS old_tab NEW TABLE AS new_tab
    FOR EACH STATEMENT
    UPDATE film_text
    SET title = (SELECT n.title FROM new_tab n WHERE n.film_id = film_text.film_id),
        description = (SELECT n.description FROM new_tab n WHERE n.film_id = film_text.film_id)
    WHERE film_text.film_id IN (SELECT o.film_id FROM old_tab o);

-- Trigger de Deleção
CREATE TRIGGER del_film_text
    AFTER DELETE ON film
    REFERENCING OLD ROW AS old_row
    FOR EACH ROW
    DELETE FROM film_text WHERE film_text.film_id = old_row.film_id;
    
--
-- Table structure for table `rental`
--

    
CREATE TABLE rental (
    rental_id INTEGER GENERATED ALWAYS AS IDENTITY,
    rental_date TIMESTAMP NOT NULL,
    inventory_id INTEGER NOT NULL,
    customer_id INTEGER NOT NULL,
    return_date TIMESTAMP,
    staff_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT rental_pkey PRIMARY KEY (rental_id),
    CONSTRAINT fk_rental_inventory FOREIGN KEY (inventory_id) REFERENCES inventory (inventory_id),
    CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

--
-- Table structure for table `payment`
--

CREATE TABLE payment (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY,
    customer_id INTEGER NOT NULL,
    staff_id INTEGER NOT NULL,
    rental_id INTEGER,
    amount DECIMAL(5,2) NOT NULL,
    payment_date TIMESTAMP NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT payment_pkey PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
    CONSTRAINT fk_payment_rental FOREIGN KEY (rental_id) REFERENCES rental (rental_id)
);


--
-- Table structure for table `staff`
--

CREATE TABLE staff (
    staff_id INTEGER GENERATED ALWAYS AS IDENTITY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    address_id INTEGER NOT NULL,
    picture BLOB, -- MEDIUMBLOB vira BLOB
    email VARCHAR(50),
    store_id INTEGER NOT NULL,
    active BOOLEAN DEFAULT TRUE NOT NULL,
    username VARCHAR(16) NOT NULL,
    password VARCHAR(40),
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT staff_pkey PRIMARY KEY (staff_id),
    CONSTRAINT fk_staff_address FOREIGN KEY (address_id) REFERENCES address (address_id)
);

--
-- Table structure for table `store`
--

CREATE TABLE store (
    store_id INTEGER GENERATED ALWAYS AS IDENTITY,
    manager_staff_id INTEGER NOT NULL,
    address_id INTEGER NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT store_pkey PRIMARY KEY (store_id),
    CONSTRAINT fk_store_staff FOREIGN KEY (manager_staff_id) REFERENCES staff (staff_id),
    CONSTRAINT fk_store_address FOREIGN KEY (address_id) REFERENCES address (address_id)
);

--
-- View structure for view `customer_list`
--

CREATE VIEW customer_list AS
SELECT 
    cu.customer_id AS ID, 
    cu.first_name || ' ' || cu.last_name AS name, 
    a.address, 
    a.postal_code AS "zip code",
    a.phone, 
    city.city, 
    country.country, 
    CASE WHEN cu.active THEN 'active' ELSE '' END AS notes, 
    cu.store_id AS SID
FROM customer AS cu 
JOIN address AS a ON cu.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id
JOIN country ON city.country_id = country.country_id;

--
-- View structure for view `film_list`
--

CREATE VIEW film_list AS
SELECT 
    f.film_id AS FID, f.title, f.description, c.name AS category, 
    f.rental_rate AS price, f.length, f.rating,
    GROUP_CONCAT(a.first_name || ' ' || a.last_name, ', ') AS actors
FROM film f
LEFT JOIN film_category fc ON f.film_id = fc.film_id
LEFT JOIN category c ON fc.category_id = c.category_id
LEFT JOIN film_actor fa ON f.film_id = fa.film_id
LEFT JOIN actor a ON fa.actor_id = a.actor_id
GROUP BY f.film_id, f.title, f.description, c.name, f.rental_rate, f.length, f.rating;

--
-- View structure for view `nicer_but_slower_film_list`
--

CREATE VIEW nicer_but_slower_film_list AS
SELECT 
    f.film_id AS FID, f.title, f.description, c.name AS category, 
    f.rental_rate AS price, f.length, f.rating,
    GROUP_CONCAT(
        UPPER(SUBSTRING(a.first_name, 1, 1)) || LOWER(SUBSTRING(a.first_name, 2)) || ' ' || 
        UPPER(SUBSTRING(a.last_name, 1, 1)) || LOWER(SUBSTRING(a.last_name, 2)), 
        ', '
    ) AS actors
FROM film f
LEFT JOIN film_category fc ON f.film_id = fc.film_id
LEFT JOIN category c ON fc.category_id = c.category_id
LEFT JOIN film_actor fa ON f.film_id = fa.film_id
LEFT JOIN actor a ON fa.actor_id = a.actor_id
GROUP BY f.film_id, f.title, f.description, c.name, f.rental_rate, f.length, f.rating;

--
-- View structure for view `staff_list`
--

CREATE VIEW staff_list AS
SELECT 
    s.staff_id AS ID, 
    s.first_name || ' ' || s.last_name AS name, 
    a.address, 
    a.postal_code AS "zip code", 
    a.phone,
    ci.city, 
    co.country, 
    s.store_id AS SID
FROM staff s 
JOIN address a ON s.address_id = a.address_id 
JOIN city ci ON a.city_id = ci.city_id
JOIN country co ON ci.country_id = co.country_id;

--
-- View structure for view `sales_by_store`
--

CREATE VIEW sales_by_store AS
SELECT 
    ci.city || ',' || co.country AS store,
    m.first_name || ' ' || m.last_name AS manager,
    SUM(p.amount) AS total_sales
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN store s ON i.store_id = s.store_id
JOIN address a ON s.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
JOIN country co ON ci.country_id = co.country_id
JOIN staff m ON s.manager_staff_id = m.staff_id
GROUP BY s.store_id, ci.city, co.country, m.first_name, m.last_name;

--
-- View structure for view `sales_by_film_category`
--

CREATE VIEW sales_by_film_category AS
SELECT
    c.name AS category,
    SUM(p.amount) AS total_sales
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY total_sales DESC;

--
-- View structure for view `actor_info`
--

CREATE VIEW actor_info AS
SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    GROUP_CONCAT(DISTINCT c.name || ': ' || (
        SELECT GROUP_CONCAT(f.title, ', ')
        FROM film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN film_actor fa ON f.film_id = fa.film_id
        WHERE fc.category_id = c.category_id
        AND fa.actor_id = a.actor_id
    ), '; ') AS film_info
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
LEFT JOIN film_category fc ON fa.film_id = fc.film_id
LEFT JOIN category c ON fc.category_id = c.category_id
GROUP BY a.actor_id, a.first_name, a.last_name;

--
-- Function structure for procedure `rewards_report` and `tmpCustomer`
-- MonetDB does not support temporary tables
--

CREATE FUNCTION rewards_report(min_monthly_purchases TINYINT, min_dollar_amount_purchased DECIMAL(10,2))
RETURNS TABLE (customer_id INTEGER, first_name VARCHAR(45), last_name VARCHAR(45))
RETURN
    WITH tmpCustomer AS (
        SELECT p.customer_id
        FROM payment p
        WHERE p.payment_date >= (CURRENT_DATE - INTERVAL '1' MONTH)
        GROUP BY p.customer_id
        HAVING SUM(p.amount) > min_dollar_amount_purchased
           AND COUNT(p.customer_id) > min_monthly_purchases
    )
    SELECT c.customer_id, c.first_name, c.last_name
    FROM tmpCustomer t
    JOIN customer c ON t.customer_id = c.customer_id;

--
-- Function `get_customer_balance`
--

CREATE FUNCTION get_customer_balance(p_cust_id INTEGER, p_eff_date TIMESTAMP) RETURNS DECIMAL(5,2)
BEGIN
    DECLARE v_rentfees DECIMAL(5,2);
    DECLARE v_payments DECIMAL(5,2);

    SET v_rentfees = (SELECT COALESCE(SUM(f.rental_rate),0)
                      FROM film f JOIN inventory i ON f.film_id = i.film_id
                      JOIN rental r ON i.inventory_id = r.inventory_id
                      WHERE r.customer_id = p_cust_id AND r.rental_date <= p_eff_date);

    SET v_payments = (SELECT COALESCE(SUM(p.amount),0)
                      FROM payment p 
                      WHERE p.customer_id = p_cust_id AND p.payment_date <= p_eff_date);

    RETURN v_rentfees - v_payments; -- Simplificado para o exemplo
END;

--
-- Function `inventory_in_stock`
--

CREATE FUNCTION inventory_in_stock(p_inv_id INTEGER) RETURNS BOOLEAN
BEGIN
    DECLARE v_rentals INTEGER;
    DECLARE v_out INTEGER;
    
    SET v_rentals = (SELECT COUNT(*) FROM rental WHERE inventory_id = p_inv_id);
    IF v_rentals = 0 THEN RETURN TRUE; END IF;

    SET v_out = (SELECT COUNT(rental_id) FROM rental WHERE inventory_id = p_inv_id AND return_date IS NULL);
    
    IF v_out > 0 THEN RETURN FALSE;
    ELSE RETURN TRUE;
    END IF;
END;

--
-- Function `film_in_stock`
--

CREATE FUNCTION film_in_stock(p_film_id INTEGER, p_store_id INTEGER) 
RETURNS TABLE (inv_id INTEGER)
RETURN 
    SELECT inventory_id 
    FROM inventory 
    WHERE film_id = p_film_id 
      AND store_id = p_store_id 
      AND inventory_in_stock(inventory_id) = TRUE;

--
-- Function `film_not_in_stock`
--
      
CREATE FUNCTION film_not_in_stock(p_film_id INTEGER, p_store_id INTEGER) 
RETURNS TABLE (inv_id INTEGER)
RETURN 
    SELECT inventory_id 
    FROM inventory 
    WHERE film_id = p_film_id 
      AND store_id = p_store_id 
      AND inventory_in_stock(inventory_id) = FALSE;

--
-- Function `inventory_held_by_customer`
--
      
CREATE FUNCTION inventory_held_by_customer(p_inv_id INTEGER) RETURNS INTEGER
BEGIN
    RETURN SELECT customer_id 
           FROM rental 
           WHERE return_date IS NULL 
           AND inventory_id = p_inv_id;
END;


