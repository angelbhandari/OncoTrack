CREATE DATABASE IF NOT EXISTS OncoTrack;
  
USE OncoTrack;

CREATE TABLE Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100),
    Contact_Number VARCHAR(20),
    Department_Type VARCHAR(50)
);
desc Department;

CREATE TABLE Oncologist (
    Oncologist_ID INT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Specialisation VARCHAR(100),
    Qualification VARCHAR(150),
    Phone_Number VARCHAR(20),
    Email VARCHAR(254),
    License_Number VARCHAR(80) NOT NULL UNIQUE,
    Experience_Years TINYINT UNSIGNED NOT NULL DEFAULT 0,
    Department_ID INT NOT NULL,
    CONSTRAINT fk_oncologist_department FOREIGN KEY (Department_ID)
      REFERENCES Department(Department_ID)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_oncologist_experience CHECK (Experience_Years >= 0)
);

desc Oncologist;

CREATE TABLE Patient (
    Patient_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Middle_Name VARCHAR(60),
    Last_Name VARCHAR(60) NOT NULL,
    Date_of_Birth DATE,
    Gender VARCHAR(30),
    Blood_Group VARCHAR(5),
    Email VARCHAR(254),
    House_No VARCHAR(30),
    Street VARCHAR(120),
    City VARCHAR(80),
    State VARCHAR(80),
    Pincode VARCHAR(12),
    Emergency_Contact_Name VARCHAR(120),
    Emergency_Contact_Number VARCHAR(20),
    Registration_Date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

-- Phone_Number is multivalued in the ER model, so map it to a separate table.
CREATE TABLE Patient_Phone (
    Patient_ID INT NOT NULL,
    Phone_Number VARCHAR(20) NOT NULL,
    Is_Active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (Patient_ID, Phone_Number),
    CONSTRAINT fk_patient_phone_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID)
      ON UPDATE CASCADE ON DELETE CASCADE
);
desc Patient;
desc Patient_Phone;
CREATE TABLE Appointment (
    Appointment_ID INT PRIMARY KEY,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Appointment_Type VARCHAR(50),
    Reason VARCHAR(500),
    Status ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
    Patient_ID INT NOT NULL,
    Oncologist_ID INT NOT NULL,
    CONSTRAINT fk_appointment_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_oncologist FOREIGN KEY (Oncologist_ID)
      REFERENCES Oncologist(Oncologist_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Cancer_Diagnosis (
    Diagnosis_ID INT PRIMARY KEY,
    Cancer_Type VARCHAR(100) NOT NULL,
    Cancer_Site VARCHAR(100) NOT NULL,
    Cancer_Stage VARCHAR(30),
    Grade VARCHAR(30),
    Diagnosis_Date DATE NOT NULL,
    Diagnostic_Notes TEXT,
    Patient_ID INT NOT NULL,
    Diagnosed_By INT NOT NULL,
    CONSTRAINT fk_diagnosis_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_diagnosis_oncologist FOREIGN KEY (Diagnosed_By)
      REFERENCES Oncologist(Oncologist_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

desc Appointment;
desc Cancer_Diagnosis;

CREATE TABLE Treatment_Plan (
    Treatment_Plan_ID INT PRIMARY KEY,
    Diagnosis_ID INT NOT NULL,
    Oncologist_ID INT NOT NULL,
    Treatment_Type VARCHAR(60) NOT NULL,
    Start_Date DATE NOT NULL,
    Expected_End_Date DATE,
    Actual_End_Date DATE,
    Treatment_Goal VARCHAR(200),
    Status ENUM('Planned','Active','Completed','Suspended','Cancelled') NOT NULL DEFAULT 'Planned',
    Notes TEXT,
    CONSTRAINT fk_plan_diagnosis FOREIGN KEY (Diagnosis_ID)
      REFERENCES Cancer_Diagnosis(Diagnosis_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_plan_oncologist FOREIGN KEY (Oncologist_ID)
      REFERENCES Oncologist(Oncologist_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_plan_expected_dates CHECK (Expected_End_Date IS NULL OR Expected_End_Date >= Start_Date),
    CONSTRAINT chk_plan_actual_dates CHECK (Actual_End_Date IS NULL OR Actual_End_Date >= Start_Date),
    CONSTRAINT chk_completed_plan_end CHECK (Status <> 'Completed' OR Actual_End_Date IS NOT NULL)
);

CREATE TABLE Chemotherapy_Session (
    Treatment_Plan_ID INT NOT NULL,
    Session_Number INT NOT NULL,
    Session_Date DATE NOT NULL,
    Start_Time TIME,
    End_Time TIME,
    Drug_Protocol VARCHAR(200),
    Dosage VARCHAR(100),
    Administration_Status ENUM('Scheduled','Completed','Cancelled','Postponed') NOT NULL DEFAULT 'Scheduled',
    Remarks TEXT,
    PRIMARY KEY (Treatment_Plan_ID, Session_Number),
    CONSTRAINT fk_chemo_plan FOREIGN KEY (Treatment_Plan_ID)
      REFERENCES Treatment_Plan(Treatment_Plan_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_chemo_session_number CHECK (Session_Number > 0),
    CONSTRAINT chk_chemo_times CHECK (End_Time IS NULL OR Start_Time IS NULL OR End_Time >= Start_Time)
);

CREATE TABLE Radiotherapy_Session (
    Treatment_Plan_ID INT NOT NULL,
    Session_Number INT NOT NULL,
    Session_Date DATE NOT NULL,
    Start_Time TIME,
    End_Time TIME,
    Radiation_Type VARCHAR(100),
    Dose DECIMAL(10,3),
    Treatment_Area VARCHAR(150),
    Status ENUM('Scheduled','Completed','Cancelled','Postponed') NOT NULL DEFAULT 'Scheduled',
    Remarks TEXT,
    PRIMARY KEY (Treatment_Plan_ID, Session_Number),
    CONSTRAINT fk_radiotherapy_plan FOREIGN KEY (Treatment_Plan_ID)
      REFERENCES Treatment_Plan(Treatment_Plan_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_radio_session_number CHECK (Session_Number > 0),
    CONSTRAINT chk_radio_dose CHECK (Dose IS NULL OR Dose >= 0),
    CONSTRAINT chk_radio_times CHECK (End_Time IS NULL OR Start_Time IS NULL OR End_Time >= Start_Time)
);

desc Treatment_Plan;
desc Chemotherapy_Session;
desc Radiotherapy_Session;
CREATE TABLE Laboratory_Test (
    Lab_Test_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Ordered_By INT NOT NULL,
    Test_Name VARCHAR(120) NOT NULL,
    Test_Type VARCHAR(80),
    Ordered_Date DATE NOT NULL,
    Sample_Date DATE,
    Result_Date DATE,
    Result_Value VARCHAR(255),
    Unit VARCHAR(40),
    Reference_Range VARCHAR(100),
    Result_Status ENUM('Pending','Completed','Abnormal','Cancelled') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_lab_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lab_oncologist FOREIGN KEY (Ordered_By)
      REFERENCES Oncologist(Oncologist_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_lab_dates CHECK (
      (Sample_Date IS NULL OR Sample_Date >= Ordered_Date) AND
      (Result_Date IS NULL OR Sample_Date IS NULL OR Result_Date >= Sample_Date)
    )
);

CREATE TABLE Medicine (
    Medicine_ID INT PRIMARY KEY,
    Medicine_Name VARCHAR(150) NOT NULL,
    Generic_Name VARCHAR(150),
    Medicine_Type VARCHAR(80),
    Strength VARCHAR(80),
    Dosage_Form VARCHAR(80),
    Unit_Price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Stock_Quantity INT UNSIGNED NOT NULL DEFAULT 0,
    Expiry_Date DATE NOT NULL,
    CONSTRAINT chk_medicine_price CHECK (Unit_Price >= 0),
    CONSTRAINT chk_medicine_stock CHECK (Stock_Quantity >= 0)
);

-- Resolves Treatment Plan M:N Medicine relationship and its relationship attributes.
CREATE TABLE Treatment_Plan_Medicine (
    Treatment_Plan_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Dosage VARCHAR(100),
    Frequency VARCHAR(100),
    Route VARCHAR(60),
    Start_Date DATE,
    End_Date DATE,
    Quantity INT UNSIGNED NOT NULL DEFAULT 1,
    Instructions VARCHAR(500),
    PRIMARY KEY (Treatment_Plan_ID, Medicine_ID),
    CONSTRAINT fk_tpm_plan FOREIGN KEY (Treatment_Plan_ID)
      REFERENCES Treatment_Plan(Treatment_Plan_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_tpm_medicine FOREIGN KEY (Medicine_ID)
      REFERENCES Medicine(Medicine_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tpm_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_tpm_dates CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date)
);

desc Treatment_Plan_Medicine; 
desc medicine;
desc laboratory_Test;
CREATE TABLE Admission (
    Admission_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Admission_Date DATE NOT NULL,
    Discharge_Date DATE,
    Admission_Type ENUM('Planned','Emergency','Day Care') NOT NULL,
    Ward VARCHAR(80) NOT NULL,
    Bed_Number VARCHAR(30) NOT NULL,
    Admission_Reason VARCHAR(500),
    Discharge_Status ENUM('Active','Discharged','Transferred') NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_admission_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_admission_dates CHECK (Discharge_Date IS NULL OR Discharge_Date >= Admission_Date)
);

desc admission;

CREATE TABLE Bill (
    Bill_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Bill_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Consultation_Charges DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Laboratory_Charges DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Treatment_Charges DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Medicine_Charges DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Admission_Charges DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Paid_Amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Payment_Status ENUM('Unpaid','Partially Paid','Paid') NOT NULL DEFAULT 'Unpaid',
    Payment_Method VARCHAR(50),
    CONSTRAINT fk_bill_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_bill_charges CHECK (
      Consultation_Charges >= 0 AND Laboratory_Charges >= 0 AND
      Treatment_Charges >= 0 AND Medicine_Charges >= 0 AND Admission_Charges >= 0
    ),
    CONSTRAINT chk_bill_paid CHECK (Paid_Amount >= 0 AND Paid_Amount <=
      Consultation_Charges + Laboratory_Charges + Treatment_Charges + Medicine_Charges + Admission_Charges)
);
desc Bill;
CREATE VIEW Bill_Summary AS
SELECT Bill_ID, Patient_ID, Bill_Date,
       Consultation_Charges + Laboratory_Charges + Treatment_Charges
       + Medicine_Charges + Admission_Charges AS Total_Amount,
       Paid_Amount,
       (Consultation_Charges + Laboratory_Charges + Treatment_Charges
       + Medicine_Charges + Admission_Charges - Paid_Amount) AS Balance_Amount,
       Payment_Status, Payment_Method
FROM Bill;

CREATE VIEW Treatment_Plan_Summary AS
SELECT Treatment_Plan_ID, Diagnosis_ID, Oncologist_ID, Treatment_Type,
       Start_Date, Expected_End_Date, Actual_End_Date,
       CASE WHEN Actual_End_Date IS NOT NULL
            THEN DATEDIFF(Actual_End_Date, Start_Date)
            ELSE NULL END AS Treatment_Duration,
       Treatment_Goal, Status, Notes
FROM Treatment_Plan;


USE OncoTrack;
SHOW TABLES;

DESC Patient;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'OncoTrack'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;


 
INSERT INTO Department VALUES
(10,'Medical Oncology','Block A','01762-220010','Clinical');

Select * from department;
 
INSERT INTO Oncologist
(Oncologist_ID,Name,Specialisation,Qualification,Phone_Number,Email,License_Number,Experience_Years,Department_ID)
VALUES
(101,'Dr Asha Mehta','Medical Oncology','MD Oncology','9876500101','asha@example.com','LIC-ONC-101',12,10);

Select * from oncologist;
 
INSERT INTO Patient
(Patient_ID,First_Name,Middle_Name,Last_Name,Date_of_Birth,Gender,Blood_Group,Email,House_No,Street,City,State,Pincode,Emergency_Contact_Name,Emergency_Contact_Number,Registration_Date)
VALUES
(1001,'Riya',NULL,'Sharma','1988-04-12','Female','B+','riya@example.com','22','Model Town','Rajpura','Punjab','140401','Neha Sharma','9876501001','2026-01-10');
 
INSERT INTO Patient_Phone (Patient_ID,Phone_Number,Is_Active) VALUES
(1001,'9876501002',TRUE);

Select * from patient_phone;
 
INSERT INTO Appointment
(Appointment_ID,Patient_ID,Oncologist_ID,Appointment_Date,Appointment_Time,Appointment_Type,Reason,Status)
VALUES
(5001,1001,101,'2026-01-12','10:30:00','Follow-up','Review consultation','Completed');
 
 Select * from appointment;
INSERT INTO Cancer_Diagnosis
(Diagnosis_ID,Patient_ID,Diagnosed_By,Cancer_Type,Cancer_Site,Cancer_Stage,Grade,Diagnosis_Date,Diagnostic_Notes)
VALUES
(6001,1001,101,'Breast Cancer','Left breast','Stage II','Grade 2','2026-01-12','Sample fictional diagnosis record');
 
Select * from cancer_diagnosis;
INSERT INTO Treatment_Plan
(Treatment_Plan_ID,Diagnosis_ID,Oncologist_ID,Treatment_Type,Start_Date,Expected_End_Date,Actual_End_Date,Treatment_Goal,Status,Notes)
VALUES
(7001,6001,101,'Chemotherapy','2026-01-20','2026-04-20',NULL,'Disease control','Active','Fictional sample plan');
 Select * from treatment_plan;
 
INSERT INTO Chemotherapy_Session
(Treatment_Plan_ID,Session_Number,Session_Date,Start_Time,End_Time,Drug_Protocol,Dosage,Administration_Status,Remarks)
VALUES
(7001,1,'2026-01-20','09:00:00','11:00:00','Protocol A','As prescribed','Completed','Sample session');

select * from chemotherapy_session;
 
INSERT INTO Radiotherapy_Session
(Treatment_Plan_ID,Session_Number,Session_Date,Start_Time,End_Time,Radiation_Type,Dose,Treatment_Area,Status,Remarks)
VALUES
(7001,1,'2026-01-22','12:00:00','12:30:00','External beam',2.000,'Target area','Scheduled','Sample session');
 
Select * from radiotherapy_session; 
INSERT INTO Laboratory_Test
(Lab_Test_ID,Patient_ID,Ordered_By,Test_Name,Test_Type,Ordered_Date,Sample_Date,Result_Date,Result_Value,Unit,Reference_Range,Result_Status)
VALUES
(8001,1001,101,'Complete Blood Count','Haematology','2026-01-13','2026-01-13','2026-01-14','Within limits','N/A','As per lab range','Completed');
 
Select * from laboratory_test;
INSERT INTO Medicine
(Medicine_ID,Medicine_Name,Generic_Name,Medicine_Type,Strength,Dosage_Form,Unit_Price,Stock_Quantity,Expiry_Date)
VALUES
(9001,'Supportive Medicine A','Generic A','Supportive','500 mg','Tablet',12.50,100,'2027-12-31');
 
 Select * from Medicine;
INSERT INTO Admission
(Admission_ID,Patient_ID,Admission_Date,Discharge_Date,Admission_Type,Ward,Bed_Number,Admission_Reason,Discharge_Status)
VALUES
(11001,1001,'2026-02-01','2026-02-03','Planned','Oncology Ward','B-12','Scheduled treatment','Discharged');
 
 Select *  from Admission;
INSERT INTO Bill
(Bill_ID,Patient_ID,Bill_Date,Consultation_Charges,Laboratory_Charges,Treatment_Charges,Medicine_Charges,Admission_Charges,Paid_Amount,Payment_Status,Payment_Method)
VALUES
(12001,1001,'2026-02-03',500.00,750.00,5000.00,250.00,3000.00,4000.00,'Partially Paid','Card');
Select * from Bill;
 
INSERT INTO treatment_plan_medicine
(Treatment_Plan_ID,Medicine_ID,Dosage,Frequency,Route,Start_Date,End_Date,Quantity,Instructions)
VALUES
(7001,9001,'500 mg','Once daily','Oral','2026-01-20','2026-02-20',30,'Take after food');

Select * from treatment_plan_medicine;

SELECT * FROM Patient;

SELECT
    p.Patient_ID,
    p.First_Name,
    p.Last_Name,
    a.Appointment_Date,
    a.Appointment_Time,
    o.Name AS Oncologist_Name
FROM Patient p
JOIN Appointment a
    ON p.Patient_ID = a.Patient_ID
JOIN Oncologist o
    ON a.Oncologist_ID = o.Oncologist_ID;
    
    
USE oncotrack;

SELECT d.Diagnosis_ID, d.Cancer_Type, d.Cancer_Stage,
       tp.Treatment_Plan_ID, tp.Treatment_Type, tp.Status,
       o.Name AS Responsible_Oncologist
FROM Cancer_Diagnosis d
JOIN Treatment_Plan tp ON tp.Diagnosis_ID = d.Diagnosis_ID
JOIN Oncologist o ON o.Oncologist_ID = tp.Oncologist_ID;
-- 


SELECT tp.Treatment_Plan_ID, m.Medicine_Name,
       pm.Dosage, pm.Frequency, pm.Route, pm.Quantity
FROM Treatment_Plan tp
JOIN Treatment_Plan_Medicine pm ON pm.Treatment_Plan_ID = tp.Treatment_Plan_ID
JOIN Medicine m ON m.Medicine_ID = pm.Medicine_ID;


SELECT lt.Lab_Test_ID, p.Patient_ID,
       CONCAT(p.First_Name, ' ', p.Last_Name) AS Patient_Name,
       lt.Test_Name, lt.Result_Status, o.Name AS Ordered_By
FROM Laboratory_Test lt
JOIN Patient p ON p.Patient_ID = lt.Patient_ID
JOIN Oncologist o ON o.Oncologist_ID = lt.Ordered_By;


SELECT Bill_ID, Patient_ID,
       Consultation_Charges + Laboratory_Charges + Treatment_Charges
       + Medicine_Charges + Admission_Charges AS Total_Amount,
       Paid_Amount,
       (Consultation_Charges + Laboratory_Charges + Treatment_Charges
       + Medicine_Charges + Admission_Charges) - Paid_Amount AS Balance_Amount
FROM Bill;

SHOW TABLES;


INSERT INTO Patient_Phone (Patient_ID, Phone_Number)
VALUES (999999, '9000000000');




USE OncoTrack;
 
DROP PROCEDURE IF EXISTS Schedule_Appointment;
 
DELIMITER $$
 
CREATE PROCEDURE Schedule_Appointment(
    IN p_appointment_id INT,
    IN p_patient_id INT,
    IN p_oncologist_id INT,
    IN p_appointment_date DATE,
    IN p_appointment_time TIME,
    IN p_appointment_type VARCHAR(50),
    IN p_reason VARCHAR(500)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SELECT 'Error: Invalid Patient ID or Oncologist ID' AS Message;
    END;
 
    DECLARE EXIT HANDLER FOR SQLSTATE '45000'
    BEGIN
        SELECT 'Error: Appointment date cannot be in the past' AS Message;
    END;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Appointment could not be scheduled' AS Message;
    END;
 
    IF p_appointment_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment date cannot be in the past';
    END IF;
 
    INSERT INTO Appointment
    (
        Appointment_ID, Patient_ID, Oncologist_ID,
        Appointment_Date, Appointment_Time,
        Appointment_Type, Reason, Status
    )
    VALUES
    (
        p_appointment_id, p_patient_id, p_oncologist_id,
        p_appointment_date, p_appointment_time,
        p_appointment_type, p_reason, 'Scheduled'
    );
 
    SELECT 'Appointment scheduled successfully' AS Message;
END $$
 
DELIMITER ;
CALL Schedule_Appointment(
    5002, 1001, 101,
    '2026-12-10', '11:00:00',
    'Follow-up', 'Routine follow-up'
);

CALL Schedule_Appointment(
    5003, 999999, 101,
    '2026-12-10', '11:30:00',
    'Consultation', 'Test invalid patient'
);

CALL Schedule_Appointment(
    5004, 1001, 101,
    '2020-01-01', '10:00:00',
    'Consultation', 'Test past date'
);

SELECT * FROM Appointment
WHERE Appointment_ID IN (5002, 5003, 5004);

DROP PROCEDURE IF EXISTS Add_Treatment_Plan;
 
DELIMITER $$
 
CREATE PROCEDURE Add_Treatment_Plan(
    IN p_plan_id INT,
    IN p_diagnosis_id INT,
    IN p_oncologist_id INT,
    IN p_treatment_type VARCHAR(60),
    IN p_start_date DATE,
    IN p_expected_end_date DATE,
    IN p_treatment_goal VARCHAR(200)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SELECT 'Error: Invalid Diagnosis ID or Oncologist ID' AS Message;
    END;
 
    DECLARE EXIT HANDLER FOR SQLSTATE '45000'
    BEGIN
        SELECT 'Error: Expected end date must not be before start date' AS Message;
    END;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Treatment plan could not be added' AS Message;
    END;
 
    IF p_expected_end_date IS NOT NULL
       AND p_expected_end_date < p_start_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expected end date must not be before start date';
    END IF;
 
    INSERT INTO Treatment_Plan
    (
        Treatment_Plan_ID, Diagnosis_ID, Oncologist_ID,
        Treatment_Type, Start_Date, Expected_End_Date,
        Actual_End_Date, Treatment_Goal, Status, Notes
    )
    VALUES
    (
        p_plan_id, p_diagnosis_id, p_oncologist_id,
        p_treatment_type, p_start_date, p_expected_end_date,
        NULL, p_treatment_goal, 'Planned', NULL
    );
 
    SELECT 'Treatment plan added successfully' AS Message;
END $$
 
DELIMITER ;

CALL Add_Treatment_Plan(
    7002, 6001, 101,
    'Chemotherapy', '2026-12-12', '2027-03-12',
    'Disease control'
);

CALL Add_Treatment_Plan(
    7003, 6001, 101,
    'Radiotherapy', '2026-12-20', '2026-12-10',
    'Test invalid date range'
);

CALL Add_Treatment_Plan(
    7004, 999999, 101,
    'Chemotherapy', '2026-12-12', '2027-03-12',
    'Test invalid diagnosis'
);

SELECT * FROM Treatment_Plan
WHERE Treatment_Plan_ID IN (7002, 7003, 7004);

 
DROP PROCEDURE IF EXISTS Display_Patient_Appointments;
 
DELIMITER $$
 
CREATE PROCEDURE Display_Patient_Appointments()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_appointment_id INT;
    DECLARE v_patient_name VARCHAR(130);
    DECLARE v_oncologist_name VARCHAR(120);
    DECLARE v_appointment_date DATE;
    DECLARE v_appointment_time TIME;
    DECLARE v_status VARCHAR(20);
 
    DECLARE appointment_cursor CURSOR FOR
        SELECT a.Appointment_ID,
               CONCAT(p.First_Name, ' ', p.Last_Name),
               o.Name,
               a.Appointment_Date,
               a.Appointment_Time,
               a.Status
        FROM Appointment a
        JOIN Patient p ON p.Patient_ID = a.Patient_ID
        JOIN Oncologist o ON o.Oncologist_ID = a.Oncologist_ID
        ORDER BY a.Appointment_Date, a.Appointment_Time;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 
    DROP TEMPORARY TABLE IF EXISTS Appointment_Result;
 
    CREATE TEMPORARY TABLE Appointment_Result (
        Appointment_ID INT,
        Patient_Name VARCHAR(130),
        Oncologist_Name VARCHAR(120),
        Appointment_Date DATE,
        Appointment_Time TIME,
        Status VARCHAR(20)
    );
 
    OPEN appointment_cursor;
 
    appointment_loop: LOOP
        FETCH appointment_cursor
        INTO v_appointment_id, v_patient_name, v_oncologist_name,
             v_appointment_date, v_appointment_time, v_status;
 
        IF v_done = 1 THEN
            LEAVE appointment_loop;
        END IF;
 
        INSERT INTO Appointment_Result
        VALUES (
            v_appointment_id, v_patient_name, v_oncologist_name,
            v_appointment_date, v_appointment_time, v_status
        );
    END LOOP;
 
    CLOSE appointment_cursor;
 
    SELECT * FROM Appointment_Result;
 
    DROP TEMPORARY TABLE Appointment_Result;
END $$
 
DELIMITER ;
 
CALL Display_Patient_Appointments();
DROP PROCEDURE IF EXISTS Calculate_Total_Outstanding_Balance;
 
DELIMITER $$
 
CREATE PROCEDURE Calculate_Total_Outstanding_Balance()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_consultation DECIMAL(12,2);
    DECLARE v_laboratory DECIMAL(12,2);
    DECLARE v_treatment DECIMAL(12,2);
    DECLARE v_medicine DECIMAL(12,2);
    DECLARE v_admission DECIMAL(12,2);
    DECLARE v_paid DECIMAL(12,2);
    DECLARE v_balance DECIMAL(15,2) DEFAULT 0.00;
 
    DECLARE bill_cursor CURSOR FOR
        SELECT Consultation_Charges, Laboratory_Charges,
               Treatment_Charges, Medicine_Charges,
               Admission_Charges, Paid_Amount
        FROM Bill;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 
    OPEN bill_cursor;
 
    bill_loop: LOOP
        FETCH bill_cursor
        INTO v_consultation, v_laboratory, v_treatment,
             v_medicine, v_admission, v_paid;
 
        IF v_done = 1 THEN
            LEAVE bill_loop;
        END IF;
 
        SET v_balance = v_balance
            + (v_consultation + v_laboratory + v_treatment
               + v_medicine + v_admission - v_paid);
    END LOOP;
 
    CLOSE bill_cursor;
 
    SELECT v_balance AS Total_Outstanding_Balance;
END $$
 
DELIMITER ;
 
CALL Calculate_Total_Outstanding_Balance();
DROP FUNCTION IF EXISTS Get_Patient_Balance;
 
DELIMITER $$
 
CREATE FUNCTION Get_Patient_Balance(p_patient_id INT)
RETURNS DECIMAL(15,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_balance DECIMAL(15,2);
 
    SELECT COALESCE(
        SUM(
            Consultation_Charges + Laboratory_Charges
            + Treatment_Charges + Medicine_Charges
            + Admission_Charges - Paid_Amount
        ), 0.00
    )
    INTO v_balance
    FROM Bill
    WHERE Patient_ID = p_patient_id;
 
    RETURN v_balance;
END $$
 
DELIMITER ;

SELECT Get_Patient_Balance(1001) AS Patient_Outstanding_Balance;
 
SELECT Patient_ID,
       Get_Patient_Balance(Patient_ID) AS Outstanding_Balance
FROM Patient;

DROP FUNCTION IF EXISTS Count_Patient_Treatment_Plans;
 
DELIMITER $$
 
CREATE FUNCTION Count_Patient_Treatment_Plans(p_patient_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count INT;
 
    SELECT COUNT(*)
    INTO v_count
    FROM Treatment_Plan tp
    JOIN Cancer_Diagnosis cd
      ON cd.Diagnosis_ID = tp.Diagnosis_ID
    WHERE cd.Patient_ID = p_patient_id;
 
    RETURN v_count;
END $$
 
DELIMITER ;
SELECT Count_Patient_Treatment_Plans(1001)
AS Total_Treatment_Plans;
 
SELECT Patient_ID,
       First_Name,
       Last_Name,
       Count_Patient_Treatment_Plans(Patient_ID)
       AS Total_Treatment_Plans
FROM Patient;




DROP TRIGGER IF EXISTS Set_Bill_Payment_Status;
 
DELIMITER $$
 
CREATE TRIGGER Set_Bill_Payment_Status
BEFORE INSERT ON Bill
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(12,2);
 
    SET v_total = NEW.Consultation_Charges
                + NEW.Laboratory_Charges
                + NEW.Treatment_Charges
                + NEW.Medicine_Charges
                + NEW.Admission_Charges;
 
    IF NEW.Paid_Amount < 0 OR NEW.Paid_Amount > v_total THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Paid amount must be between zero and total charges';
    ELSEIF NEW.Paid_Amount = 0 THEN
        SET NEW.Payment_Status = 'Unpaid';
    ELSEIF NEW.Paid_Amount = v_total THEN
        SET NEW.Payment_Status = 'Paid';
    ELSE
        SET NEW.Payment_Status = 'Partially Paid';
    END IF;
END $$
 
DELIMITER ;

INSERT INTO Bill
(
    Bill_ID, Patient_ID, Bill_Date,
    Consultation_Charges, Laboratory_Charges,
    Treatment_Charges, Medicine_Charges,
    Admission_Charges, Paid_Amount,
    Payment_Status, Payment_Method
)
VALUES
(
    12002, 1001, '2026-12-08',
    100.00, 0.00, 0.00, 0.00,
    0.00, 100.00, 'Unpaid', 'Cash'
);

SELECT Bill_ID, Paid_Amount, Payment_Status
FROM Bill
WHERE Bill_ID = 12002

INSERT INTO Bill
(
    Bill_ID, Patient_ID, Bill_Date,
    Consultation_Charges, Laboratory_Charges,
    Treatment_Charges, Medicine_Charges,
    Admission_Charges, Paid_Amount,
    Payment_Status, Payment_Method
)
VALUES
(
    12003, 1001, '2026-12-08',
    100.00, 0.00, 0.00, 0.00,
    0.00, 150.00, 'Paid', 'Cash'
);

DROP TRIGGER IF EXISTS Validate_Prescription_Stock;
 
DELIMITER $$
 
CREATE TRIGGER Validate_Prescription_Stock
BEFORE INSERT ON Treatment_Plan_Medicine
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;
    DECLARE v_expiry_date DATE;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Medicine does not exist';
    END;
 
    SELECT Stock_Quantity, Expiry_Date
    INTO v_stock, v_expiry_date
    FROM Medicine
    WHERE Medicine_ID = NEW.Medicine_ID;
 
    IF NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Prescription quantity must be greater than zero';
    ELSEIF v_expiry_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expired medicine cannot be prescribed';
    ELSEIF NEW.Quantity > v_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient medicine stock';
    END IF;
END $$
 
DELIMITER ;

INSERT INTO Treatment_Plan_Medicine
(
    Treatment_Plan_ID, Medicine_ID, Dosage, Frequency,
    Route, Start_Date, End_Date, Quantity, Instructions
)
VALUES
(
    7002, 9001, '500 mg', 'Once daily',
    'Oral', '2026-12-12', '2027-01-12',
    5, 'Take after food'
);
 
INSERT INTO Treatment_Plan_Medicine
(
    Treatment_Plan_ID, Medicine_ID, Dosage, Frequency,
    Route, Start_Date, End_Date, Quantity, Instructions
)
VALUES
(
    7002, 9001, '500 mg', 'Once daily',
    'Oral', '2026-12-12', '2027-01-12',
    1000, 'Test insufficient stock'
);

SHOW PROCEDURE STATUS
WHERE Db = 'OncoTrack';
 
SHOW FUNCTION STATUS
WHERE Db = 'OncoTrack';
 
SHOW TRIGGERS FROM OncoTrack;


