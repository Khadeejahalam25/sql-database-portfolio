-- Northwind Database SQL Queries

-- 1. Retrieve the product name and price of the most expensive product.
SELECT ProductName, UnitPrice
FROM Northwind.dbo.Products
WHERE UnitPrice = (SELECT MAX(UnitPrice) FROM Northwind.dbo.Products);

-- 2. Calculate the average order total and list all orders that exceed this average.
SELECT OrderID, SUM(UnitPrice * Quantity) AS OrderTotal
FROM Northwind.dbo.[Order Details]
GROUP BY OrderID
HAVING SUM(UnitPrice * Quantity) >
       (SELECT AVG(Total) FROM
        (SELECT SUM(UnitPrice * Quantity) AS Total
         FROM Northwind.dbo.[Order Details] GROUP BY OrderID) AS AvgOrders);

-- 3. Identify the supplier who provides the most expensive product.
SELECT s.SupplierID, s.CompanyName
FROM Northwind.dbo.Suppliers s
JOIN Northwind.dbo.Products p ON s.SupplierID = p.SupplierID
WHERE p.UnitPrice = (SELECT MAX(UnitPrice) FROM Northwind.dbo.Products);

-- 4. Determine the customer who has placed the highest number of orders.
SELECT TOP 1 CustomerID, COUNT(OrderID) AS OrderCount
FROM Northwind.dbo.Orders
GROUP BY CustomerID
ORDER BY OrderCount DESC;

-- 5. List all products from categories that contain "Beverages".
SELECT ProductName
FROM Northwind.dbo.Products
WHERE CategoryID IN
      (SELECT CategoryID FROM Northwind.dbo.Categories WHERE CategoryName LIKE '%Beverages%');

-- 6. Retrieve orders that include at least one product costing more than $50.
SELECT DISTINCT OrderID
FROM Northwind.dbo.[Order Details]
WHERE UnitPrice > 50;

-- 7. Find employees whose region is different from at least one other employee's.
SELECT DISTINCT e1.EmployeeID, e1.LastName, e1.FirstName, e1.Region
FROM Northwind.dbo.Employees e1
WHERE EXISTS (
    SELECT 1 FROM Northwind.dbo.Employees e2
    WHERE e1.Region <> e2.Region
);


-- 8. Display products more expensive than every product in "Condiments" category.
SELECT ProductName, UnitPrice
FROM Northwind.dbo.Products
WHERE UnitPrice > ALL (SELECT UnitPrice FROM Northwind.dbo.Products WHERE CategoryID =
                       (SELECT CategoryID FROM Northwind.dbo.Categories WHERE CategoryName = 'Condiments'));

-- 9. Find customers who ordered every product from the "Seafood" category.
SELECT DISTINCT c.CustomerID, c.CompanyName
FROM Northwind.dbo.Customers c
WHERE NOT EXISTS (
    SELECT p.ProductID
    FROM Northwind.dbo.Products p
    WHERE p.CategoryID = (SELECT CategoryID FROM Northwind.dbo.Categories WHERE CategoryName = 'Seafood')
    AND NOT EXISTS (
        SELECT * FROM Northwind.dbo.[Order Details] od
        JOIN Northwind.dbo.Orders o ON od.OrderID = o.OrderID
        WHERE o.CustomerID = c.CustomerID AND od.ProductID = p.ProductID
    )
);

-- 10. Retrieve Employees in Regions with More Than the Average Number of Employees.
SELECT EmployeeID, LastName, FirstName, Region
FROM Northwind.dbo.Employees
WHERE Region IN (
    SELECT Region
    FROM Northwind.dbo.Employees
    GROUP BY Region
    HAVING COUNT(EmployeeID) > (SELECT AVG(EmployeeCount) FROM
                                (SELECT COUNT(EmployeeID) AS EmployeeCount FROM Northwind.dbo.Employees GROUP BY Region) AS AvgEmployees)
);
--11
WITH OrderTotals AS (
    SELECT o.OrderID, o.CustomerID, SUM(od.UnitPrice * od.Quantity) AS OrderTotal
    FROM Northwind.dbo.Orders o
    JOIN Northwind.dbo.[Order Details] od ON o.OrderID = od.OrderID
    GROUP BY o.OrderID, o.CustomerID
),
CustomerAverages AS (
    SELECT CustomerID, AVG(OrderTotal) AS AvgOrderTotal
    FROM OrderTotals
    GROUP BY CustomerID
)
SELECT ot.OrderID, ot.CustomerID, ot.OrderTotal
FROM OrderTotals ot
JOIN CustomerAverages ca ON ot.CustomerID = ca.CustomerID
WHERE ot.OrderTotal > ca.AvgOrderTotal;

-- 13. Identify employees who processed orders from customers in 'France'.
SELECT DISTINCT e.EmployeeID, e.LastName, e.FirstName
FROM Northwind.dbo.Employees e
JOIN Northwind.dbo.Orders o ON e.EmployeeID = o.EmployeeID
WHERE o.CustomerID IN (SELECT CustomerID FROM Northwind.dbo.Customers WHERE Country = 'France');

-- 14. List employees who processed orders containing the most expensive product.
SELECT DISTINCT e.EmployeeID, e.LastName, e.FirstName
FROM Northwind.dbo.Employees e
JOIN Northwind.dbo.Orders o ON e.EmployeeID = o.EmployeeID
JOIN Northwind.dbo.[Order Details] od ON o.OrderID = od.OrderID
WHERE od.ProductID = (SELECT ProductID FROM Northwind.dbo.Products WHERE UnitPrice = (SELECT MAX(UnitPrice) FROM Northwind.dbo.Products));

-- 15. Retrieve suppliers who provide products that have been ordered by customers with the highest total purchase value.
SELECT DISTINCT s.SupplierID, s.CompanyName
FROM Northwind.dbo.Suppliers s
JOIN Northwind.dbo.Products p ON s.SupplierID = p.SupplierID
JOIN Northwind.dbo.[Order Details] od ON p.ProductID = od.ProductID
JOIN Northwind.dbo.Orders o ON od.OrderID = o.OrderID
WHERE o.CustomerID IN (
    SELECT TOP 1 CustomerID
    FROM (
        SELECT o.CustomerID, SUM(od.UnitPrice * od.Quantity) AS TotalPurchase
        FROM Northwind.dbo.Orders o
        JOIN Northwind.dbo.[Order Details] od ON o.OrderID = od.OrderID
        GROUP BY o.CustomerID
    ) AS CustomerTotals
    ORDER BY TotalPurchase DESC
);
-- 16. Retrieve each customer's name and their total order value.
SELECT c.CustomerID, c.CompanyName, SUM(od.UnitPrice * od.Quantity) AS TotalOrderValue
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN [Order Details] od ON o.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName;

-- 17. Identify employees who processed orders exceeding $50,000.
SELECT EmployeeID, LastName, FirstName, TotalOrderValue
FROM (SELECT e.EmployeeID, e.LastName, e.FirstName, SUM(od.UnitPrice * od.Quantity) AS TotalOrderValue
      FROM Employees e
      JOIN Orders o ON e.EmployeeID = o.EmployeeID
      JOIN [Order Details] od ON o.OrderID = od.OrderID
      GROUP BY e.EmployeeID, e.LastName, e.FirstName) AS OrderSummary
WHERE TotalOrderValue > 50000;

-- 18. List orders that contain products also included in Order ID 10248.
SELECT DISTINCT OrderID
FROM [Order Details]
WHERE ProductID IN (SELECT ProductID FROM [Order Details] WHERE OrderID = 10248);

 --19. Retrieve shippers handling more orders than average per shipper.
SELECT s.ShipperID, s.CompanyName
FROM Shippers s
JOIN Orders o ON s.ShipperID = o.ShipVia
GROUP BY s.ShipperID, s.CompanyName
HAVING COUNT(o.OrderID) >
       (SELECT AVG(OrderCount) FROM
        (SELECT COUNT(OrderID) AS OrderCount FROM Orders GROUP BY ShipVia) AS AvgOrders);


