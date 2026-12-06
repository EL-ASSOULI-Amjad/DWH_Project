CREATE DATABASE TrafficMonitor_DWH;
GO
USE TrafficMonitor_DWH;
GO

-- Dim_Date
CREATE TABLE Dim_Date (
    DateKey INT PRIMARY KEY,
    FullDate DATE,
    Day INT,
    Day_of_Week VARCHAR(15),
    Week INT,
    MonthNumber INT,
    MonthName VARCHAR(15),
    Quarter INT,
    Year INT,
    Season VARCHAR(20),
    Is_Weekend BIT,
    Is_Holiday BIT
);

-- Dim_Time
CREATE TABLE Dim_Time (
    TimeKey INT PRIMARY KEY,
    Hour_of_Day INT,
    Period VARCHAR(20),       -- 'Morning', 'Afternoon', 'Night'
    Is_Peak_Hour BIT
);

-- Dim_Model_Version (SCD Type 2 — models get retrained/deprecated)
CREATE TABLE Dim_Model_Version (
    ModelVersionKey INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate key
    Model_ID VARCHAR(50),                            -- Business key
    Version_Number VARCHAR(20),
    Algorithm_Type VARCHAR(50),
    Deployment_Date DATE,
    Status VARCHAR(50),
    -- SCD Type 2 tracking
    Valid_From DATE,
    Valid_To DATE,            -- NULL means current record
    Is_Current BIT,
    Is_Deleted BIT DEFAULT 0,
    Deleted_Date DATE
);

-- Dim_Location_Sensor (static — sensors don't change type/district)
CREATE TABLE Dim_Location_Sensor (
    LocationSensorKey INT IDENTITY(1,1) PRIMARY KEY,
    Sensor_ID VARCHAR(50),
    District VARCHAR(100),
    Intersection_Type VARCHAR(100)
);

-- Fact_Model_Performance
CREATE TABLE Fact_Model_Performance (
    PerformanceKey INT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT FOREIGN KEY REFERENCES Dim_Date(DateKey),
    TimeKey INT FOREIGN KEY REFERENCES Dim_Time(TimeKey),
    LocationSensorKey INT FOREIGN KEY REFERENCES Dim_Location_Sensor(LocationSensorKey),
    ModelVersionKey INT FOREIGN KEY REFERENCES Dim_Model_Version(ModelVersionKey),
    Total_Predictions INT,
    True_Positives INT,
    False_Positives INT,
    False_Negatives INT,
    Accuracy_Score FLOAT,
    Precision_Score FLOAT,
    Recall_Score FLOAT,
    F1_Score FLOAT            -- ADDED
);

-- Fact_Data_Drift (FIXED — added ModelVersionKey)
CREATE TABLE Fact_Data_Drift (
    DriftKey INT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT FOREIGN KEY REFERENCES Dim_Date(DateKey),
    TimeKey INT FOREIGN KEY REFERENCES Dim_Time(TimeKey),
    LocationSensorKey INT FOREIGN KEY REFERENCES Dim_Location_Sensor(LocationSensorKey),
    ModelVersionKey INT FOREIGN KEY REFERENCES Dim_Model_Version(ModelVersionKey),  -- ADDED
    Total_Traffic_Volume INT,
    Average_Vehicle_Speed FLOAT,
    Max_Vehicle_Speed FLOAT,
    Missing_Sensor_Readings INT,
    Drift_Score FLOAT         -- ADDED (PSI or similar)
);