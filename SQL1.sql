USE master;
GO

IF DB_ID('hospital') IS NOT NULL
BEGIN
    ALTER DATABASE hospital SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE hospital;
END
GO

CREATE DATABASE hospital;
GO

USE hospital;
GO

CREATE TABLE Hospital (
    Hospital_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200)
);

CREATE TABLE Hospital_Shares_Data (
    Source_Hospital_ID INT NOT NULL,
    Branch_Hospital_ID INT NOT NULL,
    Share_Date DATE NOT NULL,
    Data_Type VARCHAR(100) NOT NULL,
    Status VARCHAR(50),
    PRIMARY KEY (Source_Hospital_ID, Branch_Hospital_ID, Share_Date),
    FOREIGN KEY (Source_Hospital_ID) REFERENCES Hospital(Hospital_ID),
    FOREIGN KEY (Branch_Hospital_ID) REFERENCES Hospital(Hospital_ID)
);

CREATE TABLE Department (
    Dept_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Hospital_ID INT NOT NULL,
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID)
);

CREATE TABLE Room (
    Room_No INT NOT NULL PRIMARY KEY,
    Type VARCHAR(50),
    Dept_ID INT NOT NULL,
    FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Supplier (
    Supplier_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(20)
);

CREATE TABLE Inventory_Item (
    Item_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Type VARCHAR(50),
    Quantity INT,
    Min_Level INT,
    Hospital_ID INT NOT NULL,
    Supplier_ID INT NOT NULL,
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID),
    FOREIGN KEY (Supplier_ID) REFERENCES Supplier(Supplier_ID)
);

CREATE TABLE Doctor (
    Doctor_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Specialty VARCHAR(100),
    Email VARCHAR(100) UNIQUE,
    Address VARCHAR(200),
    Salary DECIMAL(10, 2),
    Hospital_ID INT NOT NULL,
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID)
);

CREATE TABLE Doctor_Phone (
    Doctor_ID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    PRIMARY KEY (Doctor_ID, Phone),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Nurse (
    Nurse_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Address VARCHAR(200),
    Salary DECIMAL(10, 2),
    Hospital_ID INT NOT NULL,
    Supervisor_Doctor_ID INT NOT NULL,
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID),
    FOREIGN KEY (Supervisor_Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Nurse_Phone (
    Nurse_ID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    PRIMARY KEY (Nurse_ID, Phone),
    FOREIGN KEY (Nurse_ID) REFERENCES Nurse(Nurse_ID)
);

CREATE TABLE Patient (
    Patient_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Birth_Date DATE,
    Age AS (DATEDIFF(YEAR, Birth_Date, GETDATE())),
    Blood_Type VARCHAR(5),
    Address VARCHAR(200),
    Hospital_ID INT NOT NULL,
    Room_No INT NOT NULL,
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID),
    FOREIGN KEY (Room_No) REFERENCES Room(Room_No)
);

CREATE TABLE Patient_Phone (
    Patient_ID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    PRIMARY KEY (Patient_ID, Phone),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Medical_History (
    Record_ID INT NOT NULL PRIMARY KEY,
    Record_Date DATE,
    Diagnosis VARCHAR(200),
    Treatment VARCHAR(200),
    Notes VARCHAR(500),
    Patient_ID INT NOT NULL,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Surgery (
    Surgery_ID INT NOT NULL PRIMARY KEY,
    Type VARCHAR(100),
    Surgery_Date DATE,
    Patient_ID INT NOT NULL,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Nurse_Cares_Patient (
    Nurse_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    PRIMARY KEY (Nurse_ID, Patient_ID),
    FOREIGN KEY (Nurse_ID) REFERENCES Nurse(Nurse_ID),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Doctor_Treats_Patient (
    Doctor_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    PRIMARY KEY (Doctor_ID, Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Doctor_Performs_Surgery (
    Doctor_ID INT NOT NULL,
    Surgery_ID INT NOT NULL,
    PRIMARY KEY (Doctor_ID, Surgery_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    FOREIGN KEY (Surgery_ID) REFERENCES Surgery(Surgery_ID)
);
GO

ALTER TABLE Doctor ADD CONSTRAINT CHK_Doctor_Salary CHECK (Salary > 0);
GO

INSERT INTO Hospital (Hospital_ID, Name, Address) VALUES
(1, 'Al-Shfaa Hospital Main Branch', 'Cairo - Nasr City'),
(2, 'Nour Hospital 2nd Branch', 'Giza - Dokki'),
(3, 'Delta Care Hospital 3rd Branch', 'Sinai - North');

INSERT INTO Hospital_Shares_Data (Source_Hospital_ID, Branch_Hospital_ID, Share_Date, Data_Type, Status) VALUES
(1, 2, '2026-10-01', 'Patient Lab Records', 'Completed'),
(1, 3, '2026-10-15', 'Inventory Stock Data', 'Pending'),
(2, 1, '2026-11-01', 'Surgery Schedules', 'Completed');

INSERT INTO Department (Dept_ID, Name, Hospital_ID) VALUES
(10, 'Heart', 1),
(20, 'Neurology', 1),
(30, 'Hormone glands', 1),
(40, 'Intensive Care', 2),
(50, 'Emergency', 3);

INSERT INTO Room (Room_No, Type, Dept_ID) VALUES
(101, 'Checkup Room', 10),
(102, 'Recovery Room', 10),
(201, 'Private Room', 20),
(301, 'Baby Room', 30),
(401, 'Isolation Room', 40);

INSERT INTO Supplier (Supplier_ID, Name, Phone) VALUES
(1, 'PharmaMed Egypt', '01001112223'),
(2, 'Alpha Medical Supplies', '01223334445'),
(3, 'CarePlus Equipment', '01115556667');

INSERT INTO Inventory_Item (Item_ID, Name, Type, Quantity, Min_Level, Hospital_ID, Supplier_ID) VALUES
(1001, 'Surgical Masks', 'Consumable', 500, 100, 1, 2),
(1002, 'Paracetamol IV', 'Medication', 40, 50, 1, 1),
(1003, 'Heart Monitor', 'Equipment', 15, 5, 1, 3),
(1004, 'Antibiotics Pack', 'Medication', 120, 30, 2, 1),
(1005, 'Syringes 5ml', 'Consumable', 25, 60, 3, 2);

INSERT INTO Doctor (Doctor_ID, Name, Specialty, Email, Address, Salary, Hospital_ID) VALUES
(1, 'Ahmed Mahmoud', 'Heart', 'ahmed.mahmoud@hospital.com', 'Cairo', 25000.00, 1),
(2, 'Saber Azzat', 'Heart', 'saber.yousre@hospital.com', 'Giza', 22000.00, 1),
(3, 'Kamal Ibrahim', 'Glands and Hormones', 'kamal@hospital.com', 'Cairo', 18000.00, 1),
(4, 'Omar Mohamed', 'Bones', 'omar.mohamed@hospital.com', 'Mansoura', 14000.00, 1),
(5, 'Mona Nour', 'Children', 'mona.nour@hospital.com', 'Giza', 12000.00, 2),
(6, 'Sara Mostafa', 'Heart', 'sara.mostafa@hospital.com', 'Cairo', 30000.00, 1),
(7, 'mohamed islam', 'Brain and Nerves', 'yassin.mohamed@hospital.com', 'Mansoura', 16000.00, 3);

INSERT INTO Doctor_Phone (Doctor_ID, Phone) VALUES
(1, '01012345678'),
(1, '01298765432'),
(2, '01122334455'),
(3, '01555667788'),
(4, '01099887766');

INSERT INTO Nurse (Nurse_ID, Name, Email, Address, Salary, Hospital_ID, Supervisor_Doctor_ID) VALUES
(1, 'Nadia Adel', 'nadia@hospital.com', 'Cairo', 8000.00, 1, 1),
(2, 'Hanaa Sami', 'hanaa@hospital.com', 'Giza', 7500.00, 1, 1),
(3, 'jana Tarek', 'kareem@hospital.com', 'Cairo', 9000.00, 1, 3),
(4, 'Salma Youssef', 'salma@hospital.com', 'Giza', 8500.00, 2, 5);

INSERT INTO Nurse_Phone (Nurse_ID, Phone) VALUES
(1, '01011112222'),
(2, '01233334444'),
(3, '01155556666');

INSERT INTO Patient (Patient_ID, Name, Birth_Date, Blood_Type, Address, Hospital_ID, Room_No) VALUES
(101, 'Ahmed Galal', '1980-05-15', 'A+', 'Cairo', 1, 101),
(102, 'Fatma Mahmoud', '1995-08-20', 'A+', 'Giza', 1, 102),
(103, 'omar Rabie', '2001-03-10', 'A+', 'Cairo', 1, 201),
(104, 'Dina Samir', '1975-12-01', 'AB+', 'Mansoura', 1, 301),
(105, 'Ziad Tamer', '2015-07-25', 'O-', 'Giza', 2, 401);

INSERT INTO Patient_Phone (Patient_ID, Phone) VALUES
(101, '01000000001'),
(101, '01200000002'),
(102, '01100000003'),
(103, '01500000004');

INSERT INTO Medical_History (Record_ID, Record_Date, Diagnosis, Treatment, Notes, Patient_ID) VALUES
(1, '2026-10-10', 'Heart Attack', 'Heart Medicine and Rest', 'Check heart rate every day', 101),
(2, '2026-10-12', 'Chest Pain', 'Pain Relief Medicine', 'Avoid heavy work and stress', 102),
(3, '2026-10-18', 'Bad Headache', 'Headache Pills', 'Stay away from bright light and loud noise', 103),
(4, '2026-11-02', 'Broken Knee', 'Physical Therapy', 'Do not put weight on the knee yet', 104);

INSERT INTO Surgery (Surgery_ID, Type, Surgery_Date, Patient_ID) VALUES
(501, 'Open Heart Surgery', '2026-10-15', 101),
(502, 'Brain Tumor Removal', '2026-10-22', 103),
(503, 'Knee Replacement', '2026-11-05', 104);

INSERT INTO Nurse_Cares_Patient (Nurse_ID, Patient_ID) VALUES
(1, 101), (1, 102), (2, 102), (3, 103), (4, 105);

INSERT INTO Doctor_Treats_Patient (Doctor_ID, Patient_ID) VALUES
(1, 101), (1, 102), (2, 101), (3, 103), (4, 104), (5, 105), (6, 101);

INSERT INTO Doctor_Performs_Surgery (Doctor_ID, Surgery_ID) VALUES
(1, 501), (6, 501), (3, 502), (4, 503);

UPDATE Doctor
SET Salary = 15500.00
WHERE Doctor_ID = 4;
GO
