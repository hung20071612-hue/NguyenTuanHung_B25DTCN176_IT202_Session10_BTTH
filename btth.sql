CREATE DATABASE ER_MANAGEMENT;
USE ER_MANAGEMENT;

CREATE TABLE Patients(
	Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
	Log_ID INT PRIMARY KEY AUTO_INCREMENT,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK ( Heart_Rate > 0 ),
    Blood_Pressure CHAR(6),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);


CREATE INDEX idx_vitals_logs ON Vitals_Logs (Patient_ID, Record_Time DESC);

CREATE VIEW ER_Dashboard_View AS
SELECT p.Patient_ID, p.Full_Name, p.Admission_Time, COALESCE(CAST(vl.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate, vl.Blood_Pressure,
    vl.Record_Time,
		CASE
			WHEN vl.Heart_Rate > 120 OR vl.Heart_Rate < 50 THEN 'CRITICAL'
            WHEN vl.Heart_Rate IS NULL THEN 'Pending'
            ELSE 'STABLE'
		END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs vl ON p.Patient_ID = vl.Patient_ID
AND vl.Record_Time = (
    SELECT MAX(v2.Record_Time)
    FROM Vitals_Logs v2
    WHERE v2.Patient_ID = p.Patient_ID
);