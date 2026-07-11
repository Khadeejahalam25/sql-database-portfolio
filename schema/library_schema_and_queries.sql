-- Create the database
CREATE DATABASE LibraryDB;
GO
USE LibraryDB;
GO

-- Books Table
CREATE TABLE Books (
    BookID INT PRIMARY KEY IDENTITY(1,1),
    Title VARCHAR(255) NOT NULL,
    Genre VARCHAR(100) NOT NULL,
    PublicationYear INT NOT NULL CHECK (PublicationYear > 1000 AND PublicationYear <= YEAR(GETDATE())),
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0)
);
GO

-- Members Table
CREATE TABLE Members (
    MemberID INT PRIMARY KEY IDENTITY(1,1),
    FullName VARCHAR(255) NOT NULL,
    JoinDate DATE NOT NULL DEFAULT GETDATE()
);
GO

-- Borrowings Table
CREATE TABLE Borrowings (
    BorrowID INT PRIMARY KEY IDENTITY(1,1),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID) ON DELETE CASCADE,
    BookID INT FOREIGN KEY REFERENCES Books(BookID) ON DELETE CASCADE,
    BorrowDate DATE NOT NULL DEFAULT GETDATE(),
    ReturnDate DATE NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Borrowed' CHECK (Status IN ('Borrowed', 'Returned'))
);
GO

-- Insert sample books
INSERT INTO Books (Title, Genre, PublicationYear, Price) VALUES
('Introduction to SQL', 'Technology', 2015, 45.99),
('Advanced Database Systems', 'Technology', 2018, 79.99),
('Data Science for Beginners', 'Technology', 2021, 39.99),
('Shakespeare: Complete Works', 'Literature', 1995, 120.50),
('Machine Learning Basics', 'Technology', 2020, 55.75),
('Mystery of the Lost City', 'Fiction', 2005, 25.00),
('Introduction to Physics', 'Science', 2012, 60.00),
('Deep Learning Explained', 'Technology', 2022, 90.25),
('The History of Rome', 'History', 1998, 70.00),
('The Great Gatsby', 'Literature', 1925, 10.99);

-- Insert sample members
INSERT INTO Members (FullName) VALUES
('Alice Johnson'),
('Bob Smith'),
('Charlie Brown'),
('David Williams'),
('Emma Davis'),
('Franklin Thomas'),
('Grace Hall'),
('Henry Walker'),
('Irene White'),
('Jack Lee');

-- Insert sample borrowings
INSERT INTO Borrowings (MemberID, BookID, BorrowDate, ReturnDate, Status) VALUES
(1, 1, '2024-01-10', '2024-01-20', 'Returned'),
(2, 3, '2024-02-15', NULL, 'Borrowed'),
(3, 5, '2024-01-05', '2024-02-10', 'Returned'),
(4, 7, '2024-03-01', NULL, 'Borrowed'),
(5, 2, '2024-02-10', '2024-03-15', 'Returned'),
(6, 9, '2024-02-20', '2024-03-05', 'Returned'),
(7, 4, '2024-01-22', NULL, 'Borrowed'),
(8, 6, '2024-02-12', '2024-02-28', 'Returned'),
(9, 8, '2024-03-08', NULL, 'Borrowed'),
(10, 10, '2024-01-18', '2024-02-02', 'Returned');

-- 1. Retrieve the total count of books available in the library
SELECT COUNT(*) AS TotalBooks FROM Books;

-- 2. Display all books published before the year 2000, sorted in descending order by publication year
SELECT * FROM Books WHERE PublicationYear < 2000 ORDER BY PublicationYear DESC;

-- 3. Identify the highest and lowest-priced books along with their titles and prices
SELECT Title, Price FROM Books WHERE Price = (SELECT MAX(Price) FROM Books)
UNION
SELECT Title, Price FROM Books WHERE Price = (SELECT MIN(Price) FROM Books);

-- 4. Generate a summary showing the number of books available in each genre
SELECT Genre, COUNT(*) AS BookCount FROM Books GROUP BY Genre;

-- 5. Calculate the average price of books for each genre and display only those genres where the average price exceeds $50
SELECT Genre, AVG(Price) AS AvgPrice FROM Books GROUP BY Genre HAVING AVG(Price) > 50;

-- 6. Extract and display the first three characters of each book title, ensuring unique results
SELECT DISTINCT LEFT(Title, 3) AS TitlePrefix FROM Books;

-- 7. List all books that have the word "Advanced" in their title, sorted alphabetically
SELECT * FROM Books WHERE Title LIKE '%Advanced%' ORDER BY Title;

-- 8. Convert and display all book titles in uppercase and order by title length in descending order
SELECT UPPER(Title) AS UppercaseTitle, LEN(Title) AS TitleLength FROM Books ORDER BY TitleLength DESC;

-- 9. Compute the total cost of all books available, rounding to two decimal places
SELECT ROUND(SUM(Price), 2) AS TotalBookCost FROM Books;

-- 10. Determine the total number of years since each book was published
SELECT Title, YEAR(GETDATE()) - PublicationYear AS BookAge FROM Books;

-- 11. Identify books published in the last 10 years
SELECT * FROM Books WHERE PublicationYear >= YEAR(GETDATE()) - 10 ORDER BY PublicationYear DESC;

-- 12. Retrieve the most recent borrow date in MM-DD-YYYY format
SELECT FORMAT(MAX(BorrowDate), 'MM-dd-yyyy') AS MostRecentBorrow FROM Borrowings;

-- 13. List books borrowed for more than 30 days before being returned
SELECT b.Title, DATEDIFF(DAY, br.BorrowDate, br.ReturnDate) AS DaysBorrowed 
FROM Borrowings br JOIN Books b ON br.BookID = b.BookID 
WHERE DATEDIFF(DAY, br.BorrowDate, br.ReturnDate) > 30;

-- 14. Find books priced higher than the average book price
SELECT * FROM Books WHERE Price > (SELECT AVG(Price) FROM Books);

-- 15. Report grouping books by genre with total book price > $500
SELECT Genre, SUM(Price) AS TotalPrice FROM Books GROUP BY Genre HAVING SUM(Price) > 500;

-- 16. Highest price of books per genre, only for genres where the max price > $100
SELECT Genre, MAX(Price) AS MaxPrice FROM Books GROUP BY Genre HAVING MAX(Price) > 100;

-- 17. Identify books borrowed more than 5 times
SELECT b.Title, COUNT(*) AS BorrowCount FROM Borrowings br
JOIN Books b ON br.BookID = b.BookID GROUP BY b.Title HAVING COUNT(*) > 5;

-- 18. Absolute price difference between the most and least expensive book
SELECT ABS(MAX(Price) - MIN(Price)) AS PriceDifference FROM Books;

-- 19. Total books borrowed in each month of the current year
SELECT MONTH(BorrowDate) AS Month, COUNT(*) AS BorrowCount 
FROM Borrowings WHERE YEAR(BorrowDate) = YEAR(GETDATE()) 
GROUP BY MONTH(BorrowDate) ORDER BY BorrowCount DESC;

-- 20. Find books never borrowed
SELECT Title, Genre FROM Books WHERE BookID NOT IN (SELECT DISTINCT BookID FROM Borrowings);

-- 21. Count how many books are currently borrowed and returned
SELECT Status, COUNT(*) AS Count FROM Borrowings GROUP BY Status;
