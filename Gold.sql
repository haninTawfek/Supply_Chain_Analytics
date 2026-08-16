-- ================= 1. Dim_Customers ==================== --
Select * 
INTO Gold.Dim_Customers
From Silver.Customers;

SELECT *
FROM Gold.Dim_Customers;

ALTER TABLE Gold.Dim_Customers ALTER COLUMN Customer_id INT Not Null;
ALTER TABLE Gold.Dim_Customers ADD CONSTRAINT PK_DimCusomers Primary Key (Customer_id);
-- ====================================== --
-- ============== 2. Dim_Salesman ====================== --
Select * 
INTO Gold.Dim_Salesman
From Silver.Salesman;

SELECT *
FROM Gold.Dim_Salesman;

ALTER TABLE Gold.Dim_Salesman ALTER COLUMN Salesman_id INT Not Null;
ALTER TABLE Gold.Dim_Salesman ADD CONSTRAINT PK_DimMerchant Primary Key (Salesman_id);
-- ====================================== --
-- ============== 3. Dim_Products====================== --
Select Product_card_id,Product_name,Product_price, Category_id
INTO Gold.Dim_Products
From Silver.Products;

SELECT *
FROM Gold.Dim_Products;

ALTER TABLE Gold.Dim_Products ALTER COLUMN Product_card_id INT Not Null;
ALTER TABLE Gold.Dim_Products ADD CONSTRAINT PK_DimProduct Primary Key (Product_card_id);


-- =========================================================================================== --
-- ============== 4. Dim_Products====================== --
Select DISTINCT Category_id,Category_name,Department_id
INTO Gold.Dim_Category
From Silver.Products;

SELECT *
FROM Gold.Dim_Category;

ALTER TABLE Gold.Dim_Category ALTER COLUMN Category_id INT Not Null;
ALTER TABLE Gold.Dim_Category ADD CONSTRAINT PK_DimCategory Primary Key (Category_id);

-- =========================================================================================== --
-- ============== 5. Dim_Department====================== --
Select DISTINCT Department_id,Department_name
INTO Gold.Dim_Department
From Silver.Products;

SELECT *
FROM Gold.Dim_Department;

ALTER TABLE Gold.Dim_Department ALTER COLUMN Department_id INT Not Null;
ALTER TABLE Gold.Dim_Department ADD CONSTRAINT PK_DimDepartment Primary Key (Department_id);
-- =========================================================================================== --
-- ============== 6.Fact_Order_Items====================== --
Select  Order_item_id,Order_id,Customer_id,Salesman_id,Product_card_id,Location_Key, 
    Shipping_Key,
         Benefit_per_order,Days_for_shipping_real,Days_for_shipment_scheduled,
         Shipping_Delay,Late_delivery_risk,
         Quantity,Discount,Total,Profit_Ratio
INTO Gold.Fact_Order_Items
From Silver.Orders ;

SELECT *
FROM Gold.Fact_Order_Items;

ALTER TABLE Gold.Fact_Order_Items ALTER COLUMN Order_item_id INT Not Null;
ALTER TABLE Gold.Fact_Order_Items ADD CONSTRAINT PK_DimOrder_item Primary Key (Order_item_id);

-- =========================================================================================== --
-- ============== 6.Dim_Order====================== --
SELECT DISTINCT
    Order_id,
    Order_Status,
    CAST(CONVERT(VARCHAR(8), order_date, 112) AS INT) AS Order_Date_Key,
    CAST(CONVERT(VARCHAR(8), shipping_date, 112) AS INT) AS Shipping_Date_Key
INTO Gold.Dim_Order
FROM Silver.Orders
WHERE Order_id IS NOT NULL;

ALTER TABLE Gold.Dim_Order ALTER COLUMN Order_id INT NOT NULL;
ALTER TABLE Gold.Dim_Order ADD CONSTRAINT PK_DimOrder PRIMARY KEY (Order_id);

-- =========================================================================================== --
-- ============== 7.Dim_Location====================== --

SELECT DISTINCT
    ROW_NUMBER() OVER(ORDER BY Market, Order_Region, Order_State) AS Location_Key,
    Market,
    Order_Region,
    Order_State
INTO Gold.Dim_Location
FROM Silver.Orders;


ALTER TABLE Gold.Dim_Location 
ALTER COLUMN Location_Key INT NOT NULL;

ALTER TABLE Gold.Dim_Location 
ADD CONSTRAINT PK_DimLocation PRIMARY KEY (Location_Key);
-- =========================================================================================== --
-- ============== 8.Dim_Shipping====================== --
SELECT DISTINCT
    ROW_NUMBER() OVER(ORDER BY Shipping_Mode, Delivery_Status, [type]) AS Shipping_Key,
    Shipping_Mode,
    Delivery_Status,
    [type] AS Payment_Type
INTO Gold.Dim_Shipping
FROM Silver.Orders;

ALTER TABLE Gold.Dim_Shipping 
ALTER COLUMN Shipping_Key INT NOT NULL;

ALTER TABLE Gold.Dim_Shipping 
ADD CONSTRAINT PK_DimShipping PRIMARY KEY (Shipping_Key);
-- ===================================================================== --
-- ======= 9. Dim Date ====== --
CREATE TABLE Gold.Dim_Date(
    datekey INT NOT NULL PRIMARY KEY,
    full_date DATE NOT NULL,
    [year] INT NOT NULL,
    [quarter] INT NOT NULL,
    [month] INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    [day] INT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    is_weekend BIT NOT NULL,
    season VARCHAR(20) NOT NULL
);

DECLARE @start_date DATE, @end_date DATE, @current_date DATE;

SELECT 
    @start_date = MIN(order_date),
    @end_date   = MAX(shipping_date) 
FROM Silver.Orders;

SET @current_date = @start_date;

WHILE @current_date <= @end_date
BEGIN
    INSERT INTO Gold.Dim_Date ( 
        datekey,
        full_date,
        [year],
        [quarter], 
        [month],
        month_name,
        [day],
        day_name,
        is_weekend,
        season
    )
    SELECT 
        CAST(CONVERT(VARCHAR(8), @current_date, 112) AS INT) AS datekey, 
        @current_date AS full_date,                                     
        YEAR(@current_date) AS [year],
        DATEPART(QUARTER, @current_date) AS [quarter],
        MONTH(@current_date) AS [month],
        DATENAME(MONTH, @current_date) AS month_name,
        DAY(@current_date) AS [day],
        DATENAME(WEEKDAY, @current_date) AS day_name,
        CASE 
            WHEN DATEPART(WEEKDAY, @current_date) IN (1, 7) THEN 1
            ELSE 0
        END AS is_weekend,
        CASE 
            WHEN MONTH(@current_date) IN (12, 1, 2)  THEN 'Winter'
            WHEN MONTH(@current_date) IN (3, 4, 5)   THEN 'Spring'
            WHEN MONTH(@current_date) IN (6, 7, 8)   THEN 'Summer'
            WHEN MONTH(@current_date) IN (9, 10, 11) THEN 'Automn'
        END AS season;

    SET @current_date = DATEADD(DAY, 1, @current_date);
END;

SELECT * FROM Gold.Dim_Date;



ALTER TABLE Silver.Orders ADD Location_Key INT, Shipping_Key INT;


UPDATE O
SET O.Location_Key = L.Location_Key
FROM Silver.Orders O
JOIN Gold.Dim_Location L 
  ON O.Market = L.Market AND O.Order_Region = L.Order_Region AND O.Order_State = L.Order_State;

UPDATE O
SET O.Shipping_Key = S.Shipping_Key
FROM Silver.Orders O
JOIN Gold.Dim_Shipping S 
  ON O.Shipping_Mode = S.Shipping_Mode AND O.Delivery_Status = S.Delivery_Status AND O.[type] = S.Payment_Type;


-- ================== Foregin Keys ======== --
ALTER TABLE Gold.Dim_Order
ADD CONSTRAINT FK_Order_OrderDate 
FOREIGN KEY (Order_Date_Key) REFERENCES Gold.Dim_Date(datekey);

ALTER TABLE Gold.Dim_Order
ADD CONSTRAINT FK_Order_ShippingDate 
FOREIGN KEY (Shipping_Date_Key) REFERENCES Gold.Dim_Date(datekey);

ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Customers FOREIGN KEY ([Customer_id])
 REFERENCES Gold.Dim_Customers ([Customer_id]);

ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Salesman FOREIGN KEY ([Salesman_id])
 REFERENCES Gold.Dim_Salesman ([Salesman_id]);

 ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Product FOREIGN KEY ([Product_card_id])
 REFERENCES Gold.Dim_Products ([Product_card_id]);

 ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Order FOREIGN KEY ([Order_id])
 REFERENCES Gold.Dim_Order ([Order_id]);

 ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Location FOREIGN KEY ([Location_Key])
 REFERENCES Gold.Dim_Location ([Location_Key]);

 ALTER TABLE Gold.Fact_Order_Items
 ADD CONSTRAINT FK_Fact_Dim_Shipping FOREIGN KEY ([Shipping_Key])
 REFERENCES Gold.Dim_Shipping([Shipping_Key]);

 ALTER TABLE Gold.Dim_Products
 ADD CONSTRAINT FK_Dim_Category FOREIGN KEY ([Category_id])
 REFERENCES Gold.Dim_Category ([Category_id]);

  ALTER TABLE Gold.Dim_Category
 ADD CONSTRAINT FK_Dim_Department FOREIGN KEY ([Department_id])
 REFERENCES Gold.Dim_Department ([Department_id]);
-- ========= Indexes ============= --
CREATE INDEX IX_DimOrder_OrderDateKey ON Gold.Dim_Order (Order_Date_Key);
CREATE INDEX IX_DimOrder_ShippingDateKey ON Gold.Dim_Order (Shipping_Date_Key);

CREATE INDEX IX_Fact_CustomerId ON Gold.Fact_Order_Items (Customer_id);
CREATE INDEX IX_Fact_SalesmanId ON Gold.Fact_Order_Items (Salesman_id);
CREATE INDEX IX_Fact_ProductCardId ON Gold.Fact_Order_Items (Product_card_id);
CREATE INDEX IX_Fact_OrderId ON Gold.Fact_Order_Items (Order_id);
CREATE INDEX IX_Fact_LocationKey ON Gold.Fact_Order_Items (Location_Key);
CREATE INDEX IX_Fact_ShippingKey ON Gold.Fact_Order_Items (Shipping_Key);

CREATE INDEX IX_DimProducts_CategoryId ON Gold.Dim_Products (Category_id);

CREATE INDEX IX_DimCategory_DepartmentId ON Gold.Dim_Category (Department_id);

