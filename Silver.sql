-- =================== 1. Customers ============ --
Select 
  TRY_CAST(Customer_Id AS INT) AS Customer_id,
  TRY_CAST(Customer_Fname AS nvarchar(50)) AS first_name,
  TRY_CAST(Customer_Lname AS nvarchar(50)) AS last_name,
  LTRIM(RTRIM(ISNULL(Customer_Fname, ''))) + ' ' + LTRIM(RTRIM(ISNULL(Customer_Lname, ''))) AS full_name,
  TRY_CAST(Customer_Email AS nvarchar(255)) AS Email,
  TRY_CAST(Customer_Password AS nvarchar(255)) AS Password,
  ISNULL( LTRIM(RTRIM( Customer_Country)),'') AS Country,
  ISNULL( LTRIM(RTRIM(Customer_State)),'') AS state,
  ISNULL( LTRIM(RTRIM(Customer_City)),'') AS City,
  ISNULL( LTRIM(RTRIM(Customer_Street)),'') AS street,
  ISNULL( LTRIM(RTRIM(Customer_Segment)),'') AS Segment,
  TRY_CAST(LTRIM(RTRIM(Customer_Zipcode)) AS float) AS zip,
  TRY_CAST(Latitude AS float) AS lat,
  TRY_CAST(Longitude AS float) AS long,
  TRY_CAST(LTRIM(RTRIM(Customer_Birth_Date)) AS DATE) AS Birth_date
INTO Silver.Customers
From Bronze.Customers

select * from Silver.Customers;

Alter Table Silver.Customers Alter Column Customer_id INT NOT NULL;
Alter Table Silver.Customers ADD Constraint pk_silver_customer Primary Key (Customer_id);

ALTER TABLE Silver.Customers
DROP COLUMN first_name,last_name,Email,Password;

WITH CityAverages AS (
    SELECT 
        lat,
        long,
        AVG(lat) OVER (PARTITION BY City) AS avg_lat,
        AVG(long) OVER (PARTITION BY City) AS avg_long
    FROM Silver.Customers
)
UPDATE CityAverages
SET 
    lat = ISNULL(lat, avg_lat),
    long = ISNULL(long, avg_long)
WHERE lat IS NULL OR long IS NULL;


ALTER TABLE Silver.Customers
ADD Age AS (DATEDIFF(YEAR, Birth_date, GETDATE()));

select * from Silver.Customers;

-- ================================================== --
-- =================== 2. Salesman============ --
Select 
  TRY_CAST(Salesman_Id AS INT) AS Salesman_id,
  TRY_CAST(Salesman_Fname AS nvarchar(50)) AS first_name,
  TRY_CAST(Salesman_Lname AS nvarchar(50)) AS last_name,
  LTRIM(RTRIM(ISNULL(Salesman_Fname, ''))) + ' ' + LTRIM(RTRIM(ISNULL(Salesman_Lname, ''))) AS S_full_name,
  TRY_CAST(Salesman_Email AS nvarchar(255)) AS Email,
  ISNULL( LTRIM(RTRIM(Market)),'') AS Market,
  ISNULL( LTRIM(RTRIM(Region)),'') AS Region,
  TRY_CAST(Commission_Rate AS DECIMAL(5,4)) AS Commission_Rate,
  TRY_CAST(LTRIM(RTRIM(Hire_Date)) AS DATE) AS Hire_date
INTO Silver.Salesman
From Bronze.Salesman

select * from Silver.Salesman;

Alter Table Silver.Salesman Alter Column Salesman_id INT NOT NULL;
Alter Table Silver.Salesman ADD Constraint pk_silver_salesman Primary Key (Salesman_id);

ALTER TABLE Silver.Salesman
ADD Experience_Years AS DATEDIFF(YEAR, TRY_CAST(Hire_Date AS DATE), GETDATE());

ALTER TABLE Silver.Salesman
DROP COLUMN first_name,last_name,Email;;

select * from Silver.Salesman;

-- ========================================================================================= --
-- =================== 3. Products ============ --
Select 
  TRY_CAST(Product_Card_Id AS INT) AS Product_card_id,
  TRY_CAST(Product_Name AS nvarchar(50)) AS Product_name,
  TRY_CAST(Product_Status AS int) AS Product_status,
  ISNULL( LTRIM(RTRIM(Product_Description)),'') AS Description,
  TRY_CAST(Product_Price AS DECIMAL(5,4)) AS Product_price,
  TRY_CAST(Category_Id AS INT) AS Category_id,
  TRY_CAST(Category_Name AS nvarchar(50)) AS Category_name,
  TRY_CAST(Department_Id AS INT) AS Department_id,
  TRY_CAST(Department_Name AS nvarchar(50)) AS Department_name
INTO Silver.Products
From Bronze.Products



Alter Table Silver.Products Alter Column Product_card_id INT NOT NULL;
Alter Table Silver.Products ADD Constraint pk_silver_product Primary Key (Product_card_id);

ALTER TABLE Silver.Products
DROP COLUMN Description,Product_status;

ALTER TABLE Silver.Products
ALTER COLUMN Product_price DECIMAL(12, 2);

UPDATE S
SET S.Product_price = TRY_CAST(
    REPLACE(REPLACE(B.Product_price, '$', ''), ',', '') 
    AS DECIMAL(10,2)
)
FROM Silver.Products S
JOIN Bronze.Products B ON S.Product_card_id = B.Product_Card_Id;

UPDATE S
SET S.Product_Name = UPPER(LEFT(LTRIM(RTRIM(B.Product_Name)), 1)) + 
                     LOWER(SUBSTRING(LTRIM(RTRIM(B.Product_Name)), 2, LEN(B.Product_Name)))
FROM Silver.Products S
JOIN Bronze.Products B ON S.Product_Card_Id = B.Product_Card_Id;

select * from Silver.Products;

-- ========================================================================================= --
-- =================== 4. Orders ============ --
Select 
  TRY_CAST(Order_Id AS INT) AS Order_id,
  TRY_CAST(Order_Item_Id AS INT) AS Order_item_id,
  TRY_CAST(Customer_Id AS INT) AS Customer_id,
  TRY_CAST(salesman_id AS INT) AS Salesman_id,
  TRY_CAST(Product_Card_Id AS INT) AS Product_card_id,
  TRY_CAST(Type AS int) AS type,
  TRY_CAST(Days_for_shipping_real AS tinyint) AS Days_for_shipping_real,
  TRY_CAST(Days_for_shipment_scheduled AS tinyint) AS Days_for_shipment_scheduled ,
  TRY_CAST(Benefit_per_order AS DECIMAL(10,2)) AS Benefit_per_order,
  ISNULL( LTRIM(RTRIM(Delivery_Status)),'') AS Delivery_Status,
  TRY_CAST(Late_delivery_risk AS tinyint) AS Late_delivery_risk,
  TRY_CAST(Market AS nvarchar(50)) AS Market,
  ISNULL( LTRIM(RTRIM(Order_Region)),'') AS Order_Region,
  ISNULL( LTRIM(RTRIM(Order_State)),'') AS Order_State,
  ISNULL( LTRIM(RTRIM(Order_Status)),'') AS Order_Status,
  ISNULL( LTRIM(RTRIM(Order_Zipcode)),'') AS Order_zip,
  TRY_CAST(LTRIM(RTRIM(order_date_DateOrders))AS DATE) AS order_date,
  TRY_CAST(LTRIM(RTRIM(shipping_date_DateOrders)) AS DATE) AS shipping_date,
  TRY_CAST(Shipping_Mode AS nvarchar(50)) AS Shipping_Mode,
  TRY_CAST(Order_Item_Discount AS DECIMAL(10,2)) AS Discount,
  TRY_CAST(Order_Item_Profit_Ratio AS DECIMAL(10,2)) AS Profit_Ratio,
  TRY_CAST(Order_Item_Quantity AS INT) AS Quantity,
  TRY_CAST(Order_Item_Total AS INT) AS Total
INTO Silver.Orders
From Bronze.Orders

UPDATE S
SET S.[type] = TRY_CAST(B.[type] AS NVARCHAR(255))
FROM Silver.Orders S
JOIN Bronze.Orders B ON S.Order_item_id = B.Order_item_id;

select * from Silver.Orders;

Alter Table Silver.Orders Alter Column Order_item_id INT NOT NULL;
Alter Table Silver.Orders ADD Constraint pk_silver_order Primary Key (Order_item_id);

UPDATE Silver.Orders
SET [type] = UPPER(LEFT(LTRIM(RTRIM([type])), 1)) + 
             LOWER(SUBSTRING(LTRIM(RTRIM([type])), 2, LEN([type])))
WHERE [type] IS NOT NULL;

UPDATE Silver.Orders
SET Delivery_Status = UPPER(LEFT(LTRIM(RTRIM([Delivery_Status])), 1)) + 
             LOWER(SUBSTRING(LTRIM(RTRIM([Delivery_Status])), 2, LEN([Delivery_Status])))
WHERE Delivery_Status IS NOT NULL;

UPDATE Silver.Orders
SET Order_Region = UPPER(LEFT(LTRIM(RTRIM(Order_Region)), 1)) + 
       LOWER(SUBSTRING(LTRIM(RTRIM(Order_Region)), 2, LEN(Order_Region)))
WHERE Order_Region IS NOT NULL;

UPDATE Silver.Orders
SET Order_State = UPPER(LEFT(LTRIM(RTRIM(Order_State)), 1)) + 
       LOWER(SUBSTRING(LTRIM(RTRIM(Order_State)), 2, LEN(Order_State)))
WHERE Order_State IS NOT NULL;

UPDATE Silver.Orders
SET Order_Status = UPPER(LEFT(LTRIM(RTRIM(Order_Status)), 1)) + 
       LOWER(SUBSTRING(LTRIM(RTRIM(Order_Status)), 2, LEN(Order_Status)))
WHERE Order_Status IS NOT NULL;

UPDATE Silver.Orders
SET Shipping_Mode= UPPER(LEFT(LTRIM(RTRIM(Shipping_Mode)), 1)) + 
       LOWER(SUBSTRING(LTRIM(RTRIM(Shipping_Mode)), 2, LEN(Shipping_Mode)))
WHERE Shipping_Mode IS NOT NULL;

UPDATE Silver.Orders
SET Market = UPPER(LTRIM(RTRIM(Market)))
WHERE Market IS NOT NULL;

ALTER TABLE Silver.Orders
DROP COLUMN Order_zip;

ALTER TABLE Silver.Orders
ADD Shipping_Delay INT;

UPDATE Silver.Orders
SET Shipping_Delay = DATEDIFF(day, order_date, shipping_date) - Days_for_shipment_scheduled
WHERE order_date IS NOT NULL AND shipping_date IS NOT NULL;

select * from Silver.Orders;