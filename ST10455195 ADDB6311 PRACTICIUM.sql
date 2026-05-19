-- =========================================
-- IT Gear Dealer Database Practicum Script
-- =========================================

-- Drop tables if they exist (for reruns)
DROP TABLE sales CASCADE CONSTRAINTS;
DROP TABLE repairs CASCADE CONSTRAINTS;
DROP TABLE customer CASCADE CONSTRAINTS;
DROP TABLE stock CASCADE CONSTRAINTS;

-- =========================================
-- Step 1: Create Tables
-- =========================================
CREATE TABLE stock (
    stock_id     NUMBER(5) PRIMARY KEY,
    stock_type   VARCHAR2(20) NOT NULL,
    stock_model  VARCHAR2(30),
    manufacturer VARCHAR2(30)
);

CREATE TABLE customer (
    cust_id      VARCHAR2(5) PRIMARY KEY,
    cust_fname   VARCHAR2(20) NOT NULL,
    cust_sname   VARCHAR2(20) NOT NULL,
    cust_address VARCHAR2(50),
    cust_contact VARCHAR2(15)
);

-- 👇 Increased REPAIR_WORK length to avoid ORA-12899
CREATE TABLE repairs (
    repair_id     NUMBER(5) PRIMARY KEY,
    repair_work   VARCHAR2(100) NOT NULL,
    repair_date   DATE NOT NULL,
    repair_hours  NUMBER(2) CHECK (repair_hours > 0)
);

CREATE TABLE sales (
    sales_num   NUMBER(5) PRIMARY KEY,
    sales_date  DATE NOT NULL,
    sales_amt   NUMBER(10,2) NOT NULL,
    stock_id    NUMBER(5),
    cust_id     VARCHAR2(5),
    repair_id   NUMBER(5),
    CONSTRAINT fk_sales_stock FOREIGN KEY (stock_id)
        REFERENCES stock(stock_id),
    CONSTRAINT fk_sales_customer FOREIGN KEY (cust_id)
        REFERENCES customer(cust_id),
    CONSTRAINT fk_sales_repair FOREIGN KEY (repair_id)
        REFERENCES repairs(repair_id)
);

-- =========================================
-- Step 2: Insert Sample Data
-- =========================================
-- STOCK
INSERT INTO stock VALUES (12345, 'Desktop', 'Proline K100', 'Acer');
INSERT INTO stock VALUES (54321, 'Laptop', 'J55', 'Mecer');
INSERT INTO stock VALUES (78945, 'Server', 'HP9000', 'Samsung');
INSERT INTO stock VALUES (98754, 'Laptop', 'Aspire 450', 'HP');
INSERT INTO stock VALUES (55311, 'Notebook', 'L920', 'Lenovo');

-- CUSTOMER
INSERT INTO customer VALUES ('C115', 'Jeff', 'Willis', '3 Main Road', '0821253659');
INSERT INTO customer VALUES ('C116', 'Andre', 'Watson', '13 Cape Road', '0769658547');
INSERT INTO customer VALUES ('C117', 'Wallis', 'Smith', '3 Mountain Road', '0863256574');
INSERT INTO customer VALUES ('C118', 'Alex', 'Hanson', '8 Circle Road', '0762356587');
INSERT INTO customer VALUES ('C119', 'Bob', 'Bitterhout', '15 Main Road', '0821235258');
INSERT INTO customer VALUES ('C120', 'Thando', 'Zolani', '88 Summer Road', '0847541254');
INSERT INTO customer VALUES ('C121', 'Philip', 'Jackson', '3 Long Road', '0745556658');
INSERT INTO customer VALUES ('C122', 'Sarah', 'Jones', '7 Sea Road', '0814745745');

-- REPAIRS (all 5 records including missing ID=2)
INSERT INTO repairs VALUES (1, 'HD defragmentation', TO_DATE('15/JUL/23','DD/MON/YY'), 2);
INSERT INTO repairs VALUES (2, 'RAM module replaced. Time taken to diagnose problem', TO_DATE('18/JUL/23','DD/MON/YY'), 3);
INSERT INTO repairs VALUES (3, 'Battery Replaced', TO_DATE('19/JUL/23','DD/MON/YY'), 2);
INSERT INTO repairs VALUES (4, 'OS Upgraded', TO_DATE('20/JUL/23','DD/MON/YY'), 2);
INSERT INTO repairs VALUES (5, 'Faulty hard disk replaced', TO_DATE('25/JUL/23','DD/MON/YY'), 3);

COMMIT;

-- SALES (safe now because repair_id=2 exists)
INSERT INTO sales VALUES (101, TO_DATE('27/JUL/23','DD/MON/YY'), 1700, 98754, 'C121', 3);
INSERT INTO sales VALUES (102, TO_DATE('20/JUL/23','DD/MON/YY'), 1500, 12345, 'C120', 4);
INSERT INTO sales VALUES (103, TO_DATE('23/JUL/23','DD/MON/YY'), 1650, 55311, 'C119', 5);
INSERT INTO sales VALUES (104, TO_DATE('17/JUL/23','DD/MON/YY'), 1300, 54321, 'C117', 2);
INSERT INTO sales VALUES (105, TO_DATE('19/JUL/23','DD/MON/YY'), 1900, 12345, 'C122', 1);

COMMIT;

-- =========================================
-- Step 3: Verification Queries
-- =========================================
PROMPT ==== Verification ====
SELECT COUNT(*) AS stock_rows FROM stock;
SELECT COUNT(*) AS customer_rows FROM customer;
SELECT COUNT(*) AS repairs_rows FROM repairs;
SELECT COUNT(*) AS sales_rows FROM sales;

-- =========================================
-- IT Gear Dealer Practicum Queries
-- =========================================

-- Q2: Repairs under 3 hours
PROMPT ==== Question 2 Results ====
SELECT c.cust_fname || ' ' || c.cust_sname AS customer_name,
       r.repair_work,
       r.repair_date,
       r.repair_hours
FROM   customer c
JOIN   sales s ON c.cust_id = s.cust_id
JOIN   repairs r ON s.repair_id = r.repair_id
WHERE  r.repair_hours < 3;

-- Q3: Sales < R1500 (PL/SQL)
PROMPT ==== Question 3 Results ====
SET SERVEROUTPUT ON;
DECLARE
    v_cust_id   customer.cust_id%TYPE;
    v_stock_type stock.stock_type%TYPE;
    v_sales_amt  sales.sales_amt%TYPE;
BEGIN
    FOR rec IN (
        SELECT s.cust_id, st.stock_type, s.sales_amt
        FROM   sales s
        JOIN   stock st ON s.stock_id = st.stock_id
        WHERE  s.sales_amt < 1500
    ) LOOP
        v_cust_id   := rec.cust_id;
        v_stock_type := rec.stock_type;
        v_sales_amt  := rec.sales_amt;

        DBMS_OUTPUT.PUT_LINE('Customer: ' || v_cust_id ||
                             ' | Stock: ' || v_stock_type ||
                             ' | Amount: R' || v_sales_amt);
    END LOOP;
END;
/

-- Q4: Commission Calculation (PL/SQL)
PROMPT ==== Question 4 Results ====
SET SERVEROUTPUT ON;
DECLARE
    v_cust_id    customer.cust_id%TYPE;
    v_stock_id   stock.stock_id%TYPE;
    v_sales_num  sales.sales_num%TYPE;
    v_repair_id  repairs.repair_id%TYPE;
    v_sales_amt  sales.sales_amt%TYPE;
    v_commission NUMBER(10,2);
BEGIN
    FOR rec IN (
        SELECT s.cust_id, s.stock_id, s.sales_num,
               s.repair_id, s.sales_amt
        FROM   sales s
    ) LOOP
        v_cust_id   := rec.cust_id;
        v_stock_id  := rec.stock_id;
        v_sales_num := rec.sales_num;
        v_repair_id := rec.repair_id;
        v_sales_amt := rec.sales_amt;

        IF v_sales_amt <= 999 THEN
            v_commission := v_sales_amt * 0.05;
        ELSIF v_sales_amt BETWEEN 1000 AND 1499 THEN
            v_commission := v_sales_amt * 0.10;
        ELSE
            v_commission := v_sales_amt * 0.15;
        END IF;

        DBMS_OUTPUT.PUT_LINE('Cust: ' || v_cust_id ||
                             ' | Stock: ' || v_stock_id ||
                             ' | Sale#: ' || v_sales_num ||
                             ' | Repair: ' || v_repair_id ||
                             ' | Amount: R' || v_sales_amt ||
                             ' | Commission: R' || v_commission);
    END LOOP;
END;
/

-- =========================================
-- Q5: Create View (Repair_View)
-- =========================================
CREATE OR REPLACE VIEW Repair_View AS
SELECT c.cust_fname || ' ' || c.cust_sname AS customer_name,
       s.stock_id,
       r.repair_date,
       r.repair_work
FROM   customer c
JOIN   sales s ON c.cust_id = s.cust_id
JOIN   repairs r ON s.repair_id = r.repair_id;

-- Run the view
SELECT * FROM Repair_View;


-- =========================================
-- Q6: Create Trigger (Sales_Entry)
-- =========================================
CREATE OR REPLACE TRIGGER Sales_Entry
BEFORE INSERT OR UPDATE ON sales
FOR EACH ROW
BEGIN
    IF :NEW.sales_amt < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Sales amount cannot be less than zero.');
    END IF;
END;
/

-- Test the trigger (this should fail)
INSERT INTO sales VALUES (200, TO_DATE('01/MAY/26','DD/MON/YY'), -500, 12345, 'C115', 1);


-- =========================================
-- Q7: Stored Procedure (sp_customer_details)
-- =========================================
CREATE OR REPLACE PROCEDURE sp_customer_details (p_sales_num IN sales.sales_num%TYPE) AS
    v_cust_id    customer.cust_id%TYPE;
    v_fname      customer.cust_fname%TYPE;
    v_sname      customer.cust_sname%TYPE;
    v_contact    customer.cust_contact%TYPE;
BEGIN
    SELECT c.cust_id, c.cust_fname, c.cust_sname, c.cust_contact
    INTO   v_cust_id, v_fname, v_sname, v_contact
    FROM   customer c
    JOIN   sales s ON c.cust_id = s.cust_id
    WHERE  s.sales_num = p_sales_num;

    DBMS_OUTPUT.PUT_LINE('Customer ID: ' || v_cust_id);
    DBMS_OUTPUT.PUT_LINE('Name: ' || v_fname || ' ' || v_sname);
    DBMS_OUTPUT.PUT_LINE('Contact: ' || v_contact);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No customer found for sales number ' || p_sales_num);
END;
/

SET SERVEROUTPUT ON;
EXEC sp_customer_details(101);


-- =========================================
-- Q8: Function (fn_IT_Gear) - simplified version
-- =========================================
CREATE OR REPLACE FUNCTION fn_IT_Gear (p_stock_id IN stock.stock_id%TYPE)
RETURN VARCHAR2 IS
    v_output VARCHAR2(200);
    v_type   stock.stock_type%TYPE;
    v_model  stock.stock_model%TYPE;
    v_manu   stock.manufacturer%TYPE;
    v_sales_amt sales.sales_amt%TYPE;
BEGIN
    SELECT st.stock_type, st.stock_model, st.manufacturer, s.sales_amt
    INTO   v_type, v_model, v_manu, v_sales_amt
    FROM   stock st
    JOIN   sales s ON st.stock_id = s.stock_id
    WHERE  st.stock_id = p_stock_id
    AND    ROWNUM = 1;   -- ensures only one row is fetched

    v_output := 'Type: ' || v_type || ', Model: ' || v_model ||
                ', Manufacturer: ' || v_manu || ', Sales Amt: R' || v_sales_amt;

    RETURN v_output;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'No IT Gear found for stock ID ' || p_stock_id;
END;
/

SET SERVEROUTPUT ON;
DECLARE
    v_result VARCHAR2(200);
BEGIN
    v_result := fn_IT_Gear(12345);
    DBMS_OUTPUT.PUT_LINE(v_result);
END;
/


