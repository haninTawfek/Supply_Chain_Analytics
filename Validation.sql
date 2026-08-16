-- ======== 1. Customers ==============
-- =========1.Nulls =============== --
select *
from Bronze.Customers;

SELECT 
    SUM(CASE WHEN Customer_Id IS NULL OR Customer_Id = '' THEN 1 ELSE 0 END) AS blank_id,
    SUM(CASE WHEN Customer_Fname IS NULL OR Customer_Fname  = '' THEN 1 ELSE 0 END) AS blank_Fname ,
    SUM(CASE WHEN Customer_Lname  IS NULL OR Customer_Lname  = '' THEN 1 ELSE 0 END) AS blank_Lname ,
    SUM(CASE WHEN Customer_Segment  IS NULL OR Customer_Segment  = '' THEN 1 ELSE 0 END) AS blank_Segment,
    SUM(CASE WHEN Customer_City IS NULL OR Customer_City = '' THEN 1 ELSE 0 END) AS blank_City,
    SUM(CASE WHEN Customer_State IS NULL OR Customer_State = '' THEN 1 ELSE 0 END) AS blank_State,
    SUM(CASE WHEN Customer_Street IS NULL OR Customer_Street = '' THEN 1 ELSE 0 END) AS blank_street,
    SUM(CASE WHEN Customer_Zipcode IS NULL OR Customer_Zipcode  = '' THEN 1 ELSE 0 END) AS blank_Zip ,
    SUM(CASE WHEN Customer_Country  IS NULL OR Customer_Country  = '' THEN 1 ELSE 0 END) AS blank_country ,
    SUM(CASE WHEN Latitude  IS NULL OR Latitude  = '' THEN 1 ELSE 0 END) AS blank_latitude,
    SUM(CASE WHEN Longitude IS NULL OR Longitude = '' THEN 1 ELSE 0 END) AS blank_Longitude,
    SUM(CASE WHEN Customer_Birth_Date IS NULL OR Customer_Birth_Date = '' THEN 1 ELSE 0 END) AS blank_Birth
FROM Bronze.Customers;

-- ================ 2- Inconsistent Categorical Values======
Select Distinct Customer_Segment from Bronze.Customers;
Select Distinct Customer_State from Bronze.Customers;

-- ================3- Duplicates IDS======
Select Customer_Id,
  count(*) AS cnt
  from Bronze.Customers
  group by(Customer_Id)
  having COUNT(*) > 1;
-- ================4- Total Rows count======
Select count(*) AS Total_rows
  from Bronze.Customers;

----------------------------------------------------------------------
-- ======== 2. Salesman ==============
-- =========1.Nulls =============== --
select *
from Bronze.Salesman;

SELECT 
    SUM(CASE WHEN Salesman_Id IS NULL OR Salesman_Id = '' THEN 1 ELSE 0 END) AS blank_id,
    SUM(CASE WHEN Salesman_Fname IS NULL OR Salesman_Fname  = '' THEN 1 ELSE 0 END) AS blank_Fname ,
    SUM(CASE WHEN Salesman_Lname  IS NULL OR Salesman_Lname  = '' THEN 1 ELSE 0 END) AS blank_Lname ,
    SUM(CASE WHEN Salesman_Email  IS NULL OR Salesman_Email = '' THEN 1 ELSE 0 END) AS blank_Email,
    SUM(CASE WHEN Market IS NULL OR Market = '' THEN 1 ELSE 0 END) AS blank_Market,
    SUM(CASE WHEN Region IS NULL OR Region = '' THEN 1 ELSE 0 END) AS blank_Region,
    SUM(CASE WHEN Hire_Date IS NULL OR Hire_Date = '' THEN 1 ELSE 0 END) AS blank_Date,
    SUM(CASE WHEN Commission_Rate IS NULL OR Commission_Rate  = '' THEN 1 ELSE 0 END) AS blank_Commission
FROM Bronze.Salesman;

-- ================ 2- Inconsistent Categorical Values======
Select Distinct Market from Bronze.Salesman;
Select Distinct Region from Bronze.Salesman;
-- ================3- Duplicates IDS======
Select Salesman_Id,
  count(*) AS cnt
  from Bronze.Salesman
  group by(Salesman_Id)
  having COUNT(*) > 1;
-- ================4- Total Rows count======
Select count(*) AS Total_rows
  from Bronze.Salesman;

----------------------------------------------------------------------
-- ======== 3. Products ==============
-- =========1.Nulls =============== --
select *
from Bronze.Products;

SELECT 
    SUM(CASE WHEN Product_Card_Id IS NULL OR Product_Card_Id = '' THEN 1 ELSE 0 END) AS blank_id,
    SUM(CASE WHEN Product_Name IS NULL OR Product_Name  = '' THEN 1 ELSE 0 END) AS blank_Fname ,
    SUM(CASE WHEN Product_Price  IS NULL OR Product_Price  = '' THEN 1 ELSE 0 END) AS blank_price ,
    SUM(CASE WHEN Product_Status IS NULL OR Product_Status = '' THEN 1 ELSE 0 END) AS blank_Status,
    SUM(CASE WHEN Product_Description IS NULL OR Product_Description = '' THEN 1 ELSE 0 END) AS blank_description,
    SUM(CASE WHEN Category_Id IS NULL OR Category_Id  = '' THEN 1 ELSE 0 END) AS blank_Category_Id ,
    SUM(CASE WHEN Category_Name  IS NULL OR Category_Name = '' THEN 1 ELSE 0 END) AS blank_Category_name ,
    SUM(CASE WHEN Department_Id  IS NULL OR Department_Id  = '' THEN 1 ELSE 0 END) AS blank_Department_Id,
    SUM(CASE WHEN Department_Name IS NULL OR Department_Name = '' THEN 1 ELSE 0 END) AS blank_Department_name
FROM Bronze.Products;

-- ================ 2- Inconsistent Categorical Values======
Select Distinct Category_Name from Bronze.Products;
Select Distinct Product_Name from Bronze.Products;
Select Distinct Department_Name from Bronze.Products;

-- ================3- Duplicates IDS======
  Select Product_Card_Id,
  count(*) AS cnt
  from Bronze.Products
  group by(Product_Card_Id)
  having COUNT(*) > 1;
-- ================4- Total Rows count======
Select count(*) AS Total_rows
  from Bronze.Products;

----------------------------------------------------------------------
-- ======== 4. Orders ==============
-- =========1.Nulls =============== --
select *
from Bronze.Orders;

SELECT 
    SUM(CASE WHEN Order_Item_Id IS NULL OR Order_Item_Id = '' THEN 1 ELSE 0 END) AS blank_Order_Item_Id,
    SUM(CASE WHEN Type IS NULL OR Type  = '' THEN 1 ELSE 0 END) AS blank_Type ,
    SUM(CASE WHEN Market  IS NULL OR Market  = '' THEN 1 ELSE 0 END) AS blank_market ,
    SUM(CASE WHEN Shipping_Mode  IS NULL OR Shipping_Mode  = '' THEN 1 ELSE 0 END) AS blank_Shipping_Mode,
    SUM(CASE WHEN Delivery_Status IS NULL OR Delivery_Status = '' THEN 1 ELSE 0 END) AS blank_Delivery_Status,
    SUM(CASE WHEN Order_Region IS NULL OR Order_Region = '' THEN 1 ELSE 0 END) AS blank_Order_Region,
    SUM(CASE WHEN Order_State IS NULL OR Order_State = '' THEN 1 ELSE 0 END) AS blank_Order_State,
    SUM(CASE WHEN Order_Status IS NULL OR Order_Status  = '' THEN 1 ELSE 0 END) AS blank_Order_Status ,
    SUM(CASE WHEN Order_Zipcode  IS NULL OR Order_Zipcode  = '' THEN 1 ELSE 0 END) AS blank_Order_Zipcode 
FROM Bronze.Orders;

-- ================ 2- Inconsistent Categorical Values======
Select Distinct Shipping_Mode from Bronze.Orders;
Select Distinct Delivery_Status from Bronze.Orders;
Select Distinct Order_Status from Bronze.Orders;
Select Distinct Order_State from Bronze.Orders;
-- ================3- Duplicates IDS======
Select Order_Item_Id,
  count(*) AS cnt
  from Bronze.Orders
  group by(Order_Item_Id)
  having COUNT(*) > 1;
-- ================4- Total Rows count======
Select count(*) AS Total_rows
  from Bronze.Orders;

-- ==================5- Orphan customers=====
select o.* from Bronze.Orders AS o
left join Bronze.Customers AS u
    ON TRY_CAST(O.Customer_Id As int) = TRY_CAST(u.Customer_Id AS int)
WHERE u.Customer_Id IS NULL;

select o.* from Bronze.Orders AS o
left join Bronze.Products AS p
    ON TRY_CAST(o.Product_Card_Id As int) = TRY_CAST(p.Product_Card_Id AS int)
WHERE p.Product_Card_Id IS NULL;

select o.* from Bronze.Orders AS o
left join Bronze.Salesman AS s
    ON TRY_CAST(o.Salesman_Id As int) = TRY_CAST(s.Salesman_Id AS int)
WHERE s.Salesman_Id IS NULL;
----------------------------------------------------------------------
