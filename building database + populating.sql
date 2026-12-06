
CREATE DATABASE TrafficMonitor_DB;
GO
USE TrafficMonitor_DB;
GO

-- Sensors table (business key: Sensor_ID)
CREATE TABLE Sensors (
    Sensor_ID VARCHAR(50) PRIMARY KEY,
    District VARCHAR(100),
    Intersection_Type VARCHAR(100),
    Status VARCHAR(50)
);

-- Models table (NEW — needed to feed Dim_Model_Version)
CREATE TABLE Models (
    Model_ID VARCHAR(50) PRIMARY KEY,
    Version_Number VARCHAR(20),
    Algorithm_Type VARCHAR(50),
    Deployment_Date DATE,
    Status VARCHAR(50)        -- 'Active', 'Deprecated', 'Retrained'
);

-- Traffic logs (raw sensor readings → feeds Fact_Data_Drift)
CREATE TABLE Traffic_Logs (
    Log_ID INT IDENTITY(1,1) PRIMARY KEY,
    Timestamp DATETIME,
    Sensor_ID VARCHAR(50) FOREIGN KEY REFERENCES Sensors(Sensor_ID),
    Total_Traffic_Volume INT,
    Average_Vehicle_Speed FLOAT,
    Max_Vehicle_Speed FLOAT,
    Missing_Sensor_Readings INT
);

-- Prediction logs (raw model output → feeds Fact_Model_Performance)
CREATE TABLE Prediction_Logs (
    Prediction_ID INT IDENTITY(1,1) PRIMARY KEY,
    Timestamp DATETIME,
    Sensor_ID VARCHAR(50) FOREIGN KEY REFERENCES Sensors(Sensor_ID),
    Model_ID VARCHAR(50) FOREIGN KEY REFERENCES Models(Model_ID),
    Total_Predictions INT,
    True_Positives INT,
    False_Positives INT,
    False_Negatives INT
);

USE TrafficMonitor_DB;
GO

-- Step 1: Sensors first (no dependencies)
BULK INSERT Sensors
FROM 'C:\Users\User\Desktop\datawarehouse\sensors.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='\n', TABLOCK);
GO

-- Step 2: Models second (no dependencies)
BULK INSERT Models
FROM 'C:\Users\User\Desktop\datawarehouse\models.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='\n', TABLOCK);
GO

-- Step 3: Create view for Traffic_Logs FIRST, then insert
CREATE VIEW vw_Traffic_Logs AS
SELECT Timestamp, Sensor_ID, Total_Traffic_Volume, 
       Average_Vehicle_Speed, Max_Vehicle_Speed, Missing_Sensor_Readings
FROM Traffic_Logs;
GO

-- Now bulk insert into the view
BULK INSERT vw_Traffic_Logs
FROM 'C:\Users\User\Desktop\datawarehouse\traffic_logs.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='\n', TABLOCK);
GO

-- Step 4: Create view for Prediction_Logs FIRST, then insert
CREATE VIEW vw_Prediction_Logs AS
SELECT Timestamp, Sensor_ID, Model_ID, Total_Predictions,
       True_Positives, False_Positives, False_Negatives
FROM Prediction_Logs;
GO

-- Now bulk insert into the view
BULK INSERT vw_Prediction_Logs
FROM 'C:\Users\User\Desktop\datawarehouse\prediction_logs.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='\n', TABLOCK);
GO


