--1. Select the customer's name and address of all customers with orders that shipped using Speedy Express.
SELECT 
    Customers.ContactName AS CustomerName,
    Customers.Address
FROM 
    Orders
INNER JOIN 
    Shippers ON Orders.ShipVia = Shippers.ShipperID
INNER JOIN 
    Customers ON Orders.CustomerID = Customers.CustomerID
WHERE 
    Shippers.CompanyName = 'Speedy Express';


-- 2. Find the number of employees managed by each manager.
SELECT 
    Manager.LastName AS ManagerLastName,
    Manager.FirstName AS ManagerFirstName,
    COUNT(Employee.EmployeeID) AS NumberOfEmployees
FROM 
    Employees Employee
LEFT JOIN 
    Employees Manager ON Employee.ReportsTo = Manager.EmployeeID
GROUP BY 
    Manager.EmployeeID, Manager.LastName, Manager.FirstName
ORDER BY 
    Manager.LastName, Manager.FirstName;


	-- 3. Employees who placed orders to be delivered in Belgium.
SELECT DISTINCT e.FirstName, e.LastName, e.Address, e.City, e.Region
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
WHERE o.ShipCountry = 'Belgium';

-- 4. Average unit price of products supplied by each supplier.
SELECT s.SupplierID, s.CompanyName, AVG(p.UnitPrice) AS AvgUnitPrice
FROM Suppliers s
LEFT JOIN Products p ON s.SupplierID = p.SupplierID
GROUP BY s.SupplierID, s.CompanyName;

-- 5. Total number of products ordered from each supplier.
SELECT s.SupplierID, s.CompanyName, COALESCE(SUM(od.Quantity), 0) AS TotalProductsOrdered
FROM Suppliers s
LEFT JOIN Products p ON s.SupplierID = p.SupplierID
LEFT JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY s.SupplierID, s.CompanyName;

-- 6. Employees who sold to customers in the same city.
SELECT DISTINCT e.FirstName, e.LastName, e.City
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE e.City = c.City;

-- 7. Top 10 purchased products by units sold.
SELECT TOP 10 p.ProductID, p.ProductName, 
       SUM(od.Quantity) AS TotalUnitsSold
FROM OrderDetails od
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalUnitsSold DESC;

-- 8. Total number of products ordered by each customer.
SELECT c.CustomerID, c.CompanyName, COALESCE(SUM(od.Quantity), 0) AS TotalProductsOrdered
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName;

-- 9. Products and their suppliers (excluding discontinued products).
SELECT p.ProductName, s.CompanyName AS SupplierName
FROM Products p
JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE p.Discontinued = 0;

-- 10. Most recent order placed by each customer.
SELECT o.CustomerID, c.CompanyName, o.OrderID, o.OrderDate
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE o.OrderDate = (SELECT MAX(o2.OrderDate) FROM Orders o2 WHERE o2.CustomerID = o.CustomerID);

-- 11. Employees who processed more than 4 orders for a single customer.
SELECT o.EmployeeID, e.FirstName, e.LastName, o.CustomerID, COUNT(o.OrderID) AS OrderCount
FROM Orders o
JOIN Employees e ON o.EmployeeID = e.EmployeeID
GROUP BY o.EmployeeID, e.FirstName, e.LastName, o.CustomerID
HAVING COUNT(o.OrderID) > 4;

-- 12. Products where total quantity ordered exceeds 900 units.
SELECT p.ProductID, p.ProductName, SUM(od.Quantity) AS TotalQuantityOrdered
FROM OrderDetails od
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
HAVING SUM(od.Quantity) > 900;

-- 13. Suppliers supplying products to orders shipped by a specific shipper (ShipperID = 1).
SELECT DISTINCT s.SupplierID, s.CompanyName
FROM Suppliers s
JOIN Products p ON s.SupplierID = p.SupplierID
JOIN OrderDetails od ON p.ProductID = od.ProductID
JOIN Orders o ON od.OrderID = o.OrderID
WHERE o.ShipVia = 1;

-- 14. Employees handling orders for customers in the same country.
SELECT DISTINCT e.EmployeeID, e.FirstName, e.LastName, e.Country
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE e.Country = c.Country;

-- 15. Customers and their corresponding orders (including customers with no orders).
SELECT c.CustomerID, c.CompanyName, o.OrderID
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;

-- 16. Employees and their assigned territories (including unassigned employees and territories).
SELECT e.EmployeeID, e.FirstName, e.LastName, t.TerritoryID, t.TerritoryDescription
FROM Employees e
FULL OUTER JOIN EmployeeTerritories et ON e.EmployeeID = et.EmployeeID
FULL OUTER JOIN Territories t ON et.TerritoryID = t.TerritoryID;

-- 17. All possible combinations of shippers and products.
SELECT s.CompanyName AS Shipper, p.ProductName
FROM Shippers s
CROSS JOIN Products p;

-- 18. Employees and their managers.
SELECT e1.EmployeeID, e1.FirstName AS EmployeeName, e2.FirstName AS ManagerName
FROM Employees e1
LEFT JOIN Employees e2 ON e1.ReportsTo = e2.EmployeeID;

-- 19. Detailed sales report including customer and order details.
SELECT c.CompanyName, c.City, o.OrderID, o.OrderDate, SUM(od.Quantity * od.UnitPrice) AS TotalAmount
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY c.CompanyName, c.City, o.OrderID, o.OrderDate;
