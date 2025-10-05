--Question-1

select Top 5 c.name, c.CustomerID, s.TotalAmount as total_spent from Customer as c left join SalesOrder as s on c.CustomerID=s.OrderID

--Question-2
SELECT 
    s.SupplierID, 
    s.Name, 
    COUNT(pod.ProductID) AS ProductCount
FROM dbo.Supplier s
JOIN dbo.PurchaseOrder po ON s.SupplierID = po.SupplierID
JOIN dbo.PurchaseOrderDetail pod ON pod.OrderID = po.OrderID
GROUP BY s.SupplierID, s.Name
HAVING COUNT(pod.ProductID) > 10
ORDER BY s.SupplierID;


--Q-3
select p.productid , p.name , rd.Quantity from Returns as r right join ReturnDetail as rd on r.ReturnID = rd.ProductID left join Product as p on p.ProductID = r.ReturnID  

--Q-4
	SELECT 
    CategoryID, 
    CategoryName, 
    ProductName, 
    Price
FROM (
    SELECT 
        p.CategoryID, 
        c.Name AS CategoryName, 
        p.Name AS ProductName, 
        p.Price,
        DENSE_RANK() OVER (PARTITION BY p.CategoryID ORDER BY p.Price DESC) AS rankee
    FROM Category c
    JOIN Product p ON c.CategoryID = p.CategoryID
) AS sub
WHERE rankee = 1;


--Q-5
SELECT
    SO.OrderID,
    C.Name as customer_name,
    P.Name,
    CAT.Name,
    S.Name,
    OD.Quantity
FROM
    SalesOrder AS SO
JOIN
    Customer AS C ON SO.CustomerID = C.CustomerID
JOIN
    salesorderDetail AS OD ON SO.OrderID = OD.OrderID
JOIN
    Product AS P ON OD.ProductID = P.ProductID
JOIN
    Category AS CAT ON P.CategoryID = CAT.CategoryID
JOIN
    PurchaseOrderDetail AS pod ON P.ProductID = pod.ProductID
Join 
	PurchaseOrder as po on po.OrderID  = pod.OrderID
join 
	Supplier as s on  s.SupplierID = po.SupplierID

--Q-6

select s.ShipmentID , w.WarehouseID , e.Name , p.Name , sd.quantity , s.TrackingNumber
from shipment s 
join warehouse w on s.WarehouseID = w.WarehouseID
join shipmentdetail sd on s.ShipmentID = sd.ShipmentID
join product p on sd.ProductID = p.ProductID
join employee e on w.ManagerID = e.EmployeeID



--Q-7


SELECT *
FROM (
    SELECT 
        c.CustomerID, 
        c.Name AS CustomerName, 
        so.OrderID, 
        so.TotalAmount,
        RANK() OVER (PARTITION BY c.CustomerID ORDER BY so.TotalAmount DESC) AS Ranker
    FROM Customer c
    JOIN SalesOrder so ON c.CustomerID = so.CustomerID
    WHERE so.Status <> 'Cancelled'
) AS ranked
WHERE Ranker <= 3;

--8
SELECT 
    p.ProductID, 
    p.Name, 
    sod.OrderID, 
    so.OrderDate, 
    sod.Quantity,
    LAG(sod.Quantity) OVER (PARTITION BY p.ProductID ORDER BY so.OrderDate) AS PrevQuantity,
    LEAD(sod.Quantity) OVER (PARTITION BY p.ProductID ORDER BY so.OrderDate) AS NextQuantity
FROM dbo.Product p
JOIN dbo.SalesOrderDetail sod ON p.ProductID = sod.ProductID
JOIN dbo.SalesOrder so ON sod.OrderID = so.OrderID;

--9
 CREATE VIEW vw_CustomerOrderSummary
AS
SELECT 
    c.CustomerID, 
    c.Name AS CustomerName, 
    COUNT(so.OrderID) AS TotalOrders, 
    SUM(so.TotalAmount) AS TotalAmountSpent, 
    MAX(so.OrderDate) AS LastOrderDate
FROM dbo.Customer c
JOIN dbo.SalesOrder so ON c.CustomerID = so.CustomerID
GROUP BY c.CustomerID, c.Name;


--10-Q--
CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SELECT SUM(pod.TotalAmount) AS total_sales_amount_for_all_products
    FROM dbo.purchaseorder po
    JOIN dbo.purchaseorderdetail pod ON po.OrderID = pod.OrderID
    WHERE po.SupplierID = @SupplierID;
END;


EXEC sp_GetSupplierSales @SupplierID = 1;