-- Database creation
DROP DATABASE IF EXISTS InventoryDB;
CREATE DATABASE InventoryDB;
USE InventoryDB;

-- Table creation
CREATE TABLE Categories (
  CategoryID INT PRIMARY KEY AUTO_INCREMENT,
  CategoryName VARCHAR(100) NOT NULL,
  Description TEXT,
  CreatedDate DATE,
  isActive BOOLEAN DEFAULT TRUE,
  CategoryImage VARCHAR(255),
  LastUpdated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Suppliers (
  SupplierID INT PRIMARY KEY AUTO_INCREMENT,
  SupplierName VARCHAR(100) NOT NULL,
  ContactName VARCHAR(100),
  Phone VARCHAR(20),
  Email VARCHAR(100) UNIQUE,
  Address TEXT,
  Country VARCHAR(50)
);

CREATE TABLE Products (
  ProductID INT PRIMARY KEY AUTO_INCREMENT,
  ProductName VARCHAR(100) NOT NULL,
  CategoryID INT,
  SupplierID INT,
  QuantityInStock INT CHECK (QuantityInStock >= 0),
  UnitPrice DECIMAL(10,2),
  ReorderLevel INT,
  FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
  FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE Customers (
  CustomerID INT PRIMARY KEY AUTO_INCREMENT,
  CustomerName VARCHAR(100) NOT NULL,
  ContactNumber VARCHAR(20),
  Email VARCHAR(100) UNIQUE,
  Address TEXT,
  PreferredContactMethod VARCHAR(50),
  DateJoined DATE
);

CREATE TABLE Orders (
  OrderID INT PRIMARY KEY AUTO_INCREMENT,
  CustomerID INT,
  ProductID INT,
  OrderDate DATE,
  OrderStatus VARCHAR(50),
  QuantityOrdered INT CHECK (QuantityOrdered > 0),
  TotalPrice DECIMAL(10,2),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- inserting data into the tables
INSERT INTO Categories (CategoryName, Description, CreatedDate) VALUES
('Electronics', 'Electronic devices and gadgets', '2024-01-10'),
('Books', 'Various genres of books', '2024-01-12'),
('Furniture', 'Home and office furniture', '2024-01-15'),
('Toys', 'Kids educational and fun toys', '2024-01-20'),
('Clothing', 'Men and Women clothing', '2024-01-25'),
('Groceries', 'Daily grocery items', '2024-01-30'),
('Beauty', 'Beauty and personal care', '2024-02-01');

INSERT INTO Suppliers (SupplierName, ContactName, Phone, Email, Address, Country) VALUES
('Alpha Supplies', 'John Doe', '1234567890', 'john@alpha.com', '123 Elm St', 'USA'),
('Beta Traders', 'Jane Smith', '2345678901', 'jane@beta.com', '456 Oak St', 'Canada'),
('Gamma Goods', 'Michael Lee', '3456789012', 'mike@gamma.com', '789 Pine St', 'UK'),
('Delta Distributors', 'Sara Khan', '4567890123', 'sara@delta.com', '101 Maple St', 'Germany'),
('Epsilon Exporters', 'Raj Patel', '5678901234', 'raj@epsilon.com', '202 Cedar St', 'India'),
('Zeta Imports', 'Laura Gomez', '6789012345', 'laura@zeta.com', '303 Birch St', 'Spain'),
('Omega Enterprises', 'Ahmed Ali', '7890123456', 'ahmed@omega.com', '404 Walnut St', 'UAE');

INSERT INTO Products (ProductName, CategoryID, SupplierID, QuantityInStock, UnitPrice, ReorderLevel) VALUES
('Smartphone', 1, 1, 50, 299.99, 10),
('Office Chair', 3, 2, 30, 89.99, 5),
('Cookbook', 2, 3, 100, 15.99, 20),
('Teddy Bear', 4, 4, 70, 19.99, 10),
('Jeans', 5, 5, 80, 39.99, 15),
('Shampoo', 7, 6, 120, 5.99, 25),
('Apples', 6, 7, 150, 2.99, 30);

INSERT INTO Customers (CustomerName, ContactNumber, Email, Address, PreferredContactMethod, DateJoined) VALUES
('Alice Johnson', '9001234567', 'alice@example.com', '12 Flower Rd', 'Email', '2024-02-10'),
('Bob Martin', '9112345678', 'bob@example.com', '34 Hill St', 'Phone', '2024-02-11'),
('Cathy Brown', '9223456789', 'cathy@example.com', '56 Lake Ave', 'Email', '2024-02-12'),
('David Green', '9334567890', 'david@example.com', '78 Ocean Dr', 'Phone', '2024-02-13'),
('Ellen White', '9445678901', 'ellen@example.com', '90 Desert Ln', 'Email', '2024-02-14'),
('Frank Black', '9556789012', 'frank@example.com', '102 Jungle Way', 'Phone', '2024-02-15'),
('Grace Blue', '9667890123', 'grace@example.com', '114 City St', 'Email', '2024-02-16');

INSERT INTO Orders (CustomerID, ProductID, OrderDate, OrderStatus, QuantityOrdered, TotalPrice) VALUES
(1, 1, '2024-03-01', 'Pending', 2, 599.98),
(2, 2, '2024-03-02', 'Shipped', 1, 89.99),
(3, 4, '2024-03-03', 'Delivered', 3, 59.97),
(4, 5, '2024-03-04', 'Cancelled', 2, 79.98),
(5, 6, '2024-03-05', 'Pending', 5, 29.95),
(6, 7, '2024-03-06', 'Delivered', 10, 29.90),
(1, 3, '2024-03-01', 'Pending', 1, 15.99);

-- creating View
CREATE VIEW ProductStock AS
SELECT ProductName, QuantityInStock, ReorderLevel
FROM Products;

CREATE VIEW CustomerOrders AS
SELECT c.CustomerName, o.OrderID, o.OrderDate, o.OrderStatus
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID;

-- creaing Function
DELIMITER //
CREATE FUNCTION TotalStockValue() RETURNS DECIMAL(10,2) deterministic
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT SUM(QuantityInStock * UnitPrice) INTO total FROM Products;
  RETURN total;
END;//

CREATE FUNCTION GetCustomerEmail(cust_id INT) RETURNS VARCHAR(100) deterministic
BEGIN
  DECLARE email VARCHAR(100);
  SELECT Email INTO email FROM Customers WHERE CustomerID = cust_id;
  RETURN email;
END;//
DELIMITER ;

-- creating Procedure
DELIMITER //
CREATE PROCEDURE GetProductList()
BEGIN
  SELECT * FROM Products;
END;//

CREATE PROCEDURE UpdateStock(p_id INT, qty INT)
BEGIN
  UPDATE Products SET QuantityInStock = qty WHERE ProductID = p_id;
END;//
DELIMITER ;

-- Log table
CREATE TABLE ProductsLog (
  LogID INT PRIMARY KEY AUTO_INCREMENT,
  ProductID INT,
  Action VARCHAR(10),
  ChangedAt DATETIME,
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE OrdersLog (
  LogID INT PRIMARY KEY AUTO_INCREMENT,
  OrderID INT,
  Action VARCHAR(10),
  OldStatus VARCHAR(50),
  NewStatus VARCHAR(50),
  ChangedAt DATETIME,
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

CREATE TABLE CategoriesLog (
  LogID INT PRIMARY KEY AUTO_INCREMENT,
  CategoryID INT,
  Action VARCHAR(10),
  ChangedAt DATETIME,
  FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE SuppliersLog (
  LogID INT PRIMARY KEY AUTO_INCREMENT,
  SupplierID INT,
  Action VARCHAR(10),
  ChangedAt DATETIME,
  FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE CustomersLog (
  LogID INT PRIMARY KEY AUTO_INCREMENT,
  CustomerID INT,
  Action VARCHAR(10),
  ChangedAt DATETIME,
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Data validation triggers
DELIMITER //
CREATE TRIGGER ValidateOrderStatus
BEFORE INSERT ON Orders
FOR EACH ROW
BEGIN
  IF NEW.OrderStatus NOT IN ('Pending', 'Shipped', 'Delivered', 'Cancelled') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Order Status';
  END IF;
END;//

CREATE TRIGGER ValidateProductPrice
BEFORE INSERT ON Products
FOR EACH ROW
BEGIN
  IF NEW.UnitPrice <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product price must be greater than zero';
  END IF;
END;//

-- logging triggers
CREATE TRIGGER LogProductInsert
AFTER INSERT ON Products
FOR EACH ROW
BEGIN
  INSERT INTO ProductsLog(ProductID, Action, ChangedAt)
  VALUES (NEW.ProductID, 'INSERT', NOW());
END;//

CREATE TRIGGER LogProductUpdate
AFTER UPDATE ON Products
FOR EACH ROW
BEGIN
  INSERT INTO ProductsLog(ProductID, Action, ChangedAt)
  VALUES (NEW.ProductID, 'UPDATE', NOW());
END;//

CREATE TRIGGER LogProductDelete
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
  INSERT INTO ProductsLog(ProductID, Action, ChangedAt)
  VALUES (OLD.ProductID, 'DELETE', NOW());
END;//

CREATE TRIGGER LogOrderInsert
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO OrdersLog(OrderID, Action, NewStatus, ChangedAt)
  VALUES (NEW.OrderID, 'INSERT', NEW.OrderStatus, NOW());
END;//

CREATE TRIGGER LogOrderUpdate
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO OrdersLog(OrderID, Action, OldStatus, NewStatus, ChangedAt)
  VALUES (NEW.OrderID, 'UPDATE', OLD.OrderStatus, NEW.OrderStatus, NOW());
END;//

CREATE TRIGGER LogOrderDelete
AFTER DELETE ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO OrdersLog(OrderID, Action, OldStatus, ChangedAt)
  VALUES (OLD.OrderID, 'DELETE', OLD.OrderStatus, NOW());
END;//

CREATE TRIGGER LogCategoryInsert
AFTER INSERT ON Categories
FOR EACH ROW
BEGIN
  INSERT INTO CategoriesLog(CategoryID, Action, ChangedAt)
  VALUES (NEW.CategoryID, 'INSERT', NOW());
END;//

CREATE TRIGGER LogCategoryUpdate
AFTER UPDATE ON Categories
FOR EACH ROW
BEGIN
  INSERT INTO CategoriesLog(CategoryID, Action, ChangedAt)
  VALUES (NEW.CategoryID, 'UPDATE', NOW());
END;//

CREATE TRIGGER LogCategoryDelete
AFTER DELETE ON Categories
FOR EACH ROW
BEGIN
  INSERT INTO CategoriesLog(CategoryID, Action, ChangedAt)
  VALUES (OLD.CategoryID, 'DELETE', NOW());
END;//

CREATE TRIGGER LogSupplierInsert
AFTER INSERT ON Suppliers
FOR EACH ROW
BEGIN
  INSERT INTO SuppliersLog(SupplierID, Action, ChangedAt)
  VALUES (NEW.SupplierID, 'INSERT', NOW());
END;//

CREATE TRIGGER LogSupplierUpdate
AFTER UPDATE ON Suppliers
FOR EACH ROW
BEGIN
  INSERT INTO SuppliersLog(SupplierID, Action, ChangedAt)
  VALUES (NEW.SupplierID, 'UPDATE', NOW());
END;//

CREATE TRIGGER LogSupplierDelete
AFTER DELETE ON Suppliers
FOR EACH ROW
BEGIN
  INSERT INTO SuppliersLog(SupplierID, Action, ChangedAt)
  VALUES (OLD.SupplierID, 'DELETE', NOW());
END;//

CREATE TRIGGER LogCustomerInsert
AFTER INSERT ON Customers
FOR EACH ROW
BEGIN
  INSERT INTO CustomersLog(CustomerID, Action, ChangedAt)
  VALUES (NEW.CustomerID, 'INSERT', NOW());
END;//

CREATE TRIGGER LogCustomerUpdate
AFTER UPDATE ON Customers
FOR EACH ROW
BEGIN
  INSERT INTO CustomersLog(CustomerID, Action, ChangedAt)
  VALUES (NEW.CustomerID, 'UPDATE', NOW());
END;//

CREATE TRIGGER LogCustomerDelete
AFTER DELETE ON Customers
FOR EACH ROW
BEGIN
  INSERT INTO CustomersLog(CustomerID, Action, ChangedAt)
  VALUES (OLD.CustomerID, 'DELETE', NOW());
END;//
DELIMITER ;

-- Role and user
DROP ROLE IF EXISTS Manager, Clerk;
CREATE ROLE Manager, Clerk;

DROP USER IF EXISTS 'user1'@'localhost', 'user2'@'localhost';
CREATE USER 'user1'@'localhost' IDENTIFIED BY 'password1';
CREATE USER 'user2'@'localhost' IDENTIFIED BY 'password2';
GRANT SELECT, INSERT, UPDATE, DELETE ON InventoryDB.* TO Manager;
GRANT SELECT ON InventoryDB.* TO Clerk;
GRANT Manager TO 'user1'@'localhost';
GRANT Clerk TO 'user2'@'localhost';