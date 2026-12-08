SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'nitt_core'
AND table_type = 'BASE TABLE';
CREATE TABLE IF NOT EXISTS student (
    -- Primary Key (Keyed by roll_no as per PDF)
    roll_no VARCHAR(50) NOT NULL,
    
    -- Foreign Keys (Referencing Member 1's existing tables)
    person_id INT NOT NULL,
    programme_id INT NOT NULL,
    department_ou_id INT NOT NULL,
    created_by_user_id INT NOT NULL,
    
    -- Regular columns
    batch_year INT,
    category VARCHAR(100),
    status ENUM('ACTIVE', 'INACTIVE', 'GRADUATED', 'SUSPENDED', 'DROPPED'), 
    admitted_on DATE,
    cgpa DECIMAL(4,2), 
    backlog_count INT DEFAULT 0,
    mis_synced_at DATETIME,
    
    -- Define the Primary Key
    PRIMARY KEY (roll_no),
    
    -- Define the Foreign Keys
    CONSTRAINT fk_student_person FOREIGN KEY (person_id) REFERENCES person(person_id),
    CONSTRAINT fk_student_programme FOREIGN KEY (programme_id) REFERENCES programme(programme_id),
    CONSTRAINT fk_student_org_unit FOREIGN KEY (department_ou_id) REFERENCES org_unit(ou_id),
    CONSTRAINT fk_student_user_account FOREIGN KEY (created_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, CHARACTER_SET_NAME, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'nitt_core'
  AND COLUMN_NAME = 'roll_no'
  AND TABLE_NAME IN ('student', 'fee_receipt');
  
  DROP TABLE IF EXISTS fee_receipt;
  CREATE TABLE fee_receipt (
    receipt_id INT NOT NULL AUTO_INCREMENT,
    -- Matches the student table exactly
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    recorded_by_user_id INT NOT NULL,
    term VARCHAR(50),
    amount DECIMAL(10,2),
    paid_on DATE,
    mode VARCHAR(50),
    source ENUM('ONLINE', 'CASH', 'CHEQUE', 'DD', 'UPI', 'BANK_TRANSFER'),
    
    PRIMARY KEY (receipt_id),
    
    -- Foreign Keys
    CONSTRAINT fk_fee_receipt_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_fee_receipt_user FOREIGN KEY (recorded_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE scholarship_disbursal (
    disbursal_id INT NOT NULL AUTO_INCREMENT,
    -- Must match the student table exactly
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    recorded_by_user_id INT NOT NULL,
    
    scheme VARCHAR(100),
    amount DECIMAL(10,2),
    disbursed_on DATE,
    
    PRIMARY KEY (disbursal_id),
    
    CONSTRAINT fk_scholarship_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_scholarship_user FOREIGN KEY (recorded_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE transcript_request (
    transcript_id INT NOT NULL AUTO_INCREMENT,
    -- Must match the student table exactly
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    handled_by_user_id INT NOT NULL,
    
    purpose VARCHAR(255),
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'ISSUED'), -- Assumed standard statuses
    requested_on DATE,
    issued_on DATE,
    
    PRIMARY KEY (transcript_id),
    
    CONSTRAINT fk_transcript_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_transcript_user FOREIGN KEY (handled_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE hostel (
    hostel_id INT NOT NULL AUTO_INCREMENT,
    ou_id INT NOT NULL,
    warden_emp_id VARCHAR(50) NOT NULL, -- Matches employee table's emp_id
    
    name VARCHAR(100) NOT NULL,
    capacity INT,
    
    PRIMARY KEY (hostel_id),
    
    CONSTRAINT fk_hostel_org_unit FOREIGN KEY (ou_id) REFERENCES org_unit(ou_id),
    CONSTRAINT fk_hostel_warden FOREIGN KEY (warden_emp_id) REFERENCES employee(emp_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE hostel_allotment (
    allotment_id INT NOT NULL AUTO_INCREMENT,
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    hostel_id INT NOT NULL,
    allotted_by_user_id INT NOT NULL,
    supersedes_allotment_id INT NULL, -- Can be NULL if it's the first allotment
    
    room_no VARCHAR(50),
    from_date DATE,
    to_date DATE,
    
    PRIMARY KEY (allotment_id),
    
    CONSTRAINT fk_allotment_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_allotment_hostel FOREIGN KEY (hostel_id) REFERENCES hostel(hostel_id),
    CONSTRAINT fk_allotment_user FOREIGN KEY (allotted_by_user_id) REFERENCES user_account(user_id),
    -- Self-referencing Foreign Key
    CONSTRAINT fk_allotment_supersedes FOREIGN KEY (supersedes_allotment_id) REFERENCES hostel_allotment(allotment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE disciplinary_case (
    case_id INT NOT NULL AUTO_INCREMENT,
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    entered_by_user_id INT NOT NULL,
    
    case_type VARCHAR(100),
    description TEXT, -- Using TEXT for potentially long descriptions
    outcome VARCHAR(255),
    opened_on DATETIME,
    closed_on DATETIME,
    
    PRIMARY KEY (case_id),
    
    CONSTRAINT fk_disciplinary_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_disciplinary_user FOREIGN KEY (entered_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE club (
    club_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    
    PRIMARY KEY (club_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE club_membership (
    club_id INT NOT NULL,
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    
    joined_on DATE,
    
    -- Composite Primary Key
    PRIMARY KEY (club_id, roll_no),
    
    -- Foreign Keys
    CONSTRAINT fk_clubmem_club FOREIGN KEY (club_id) REFERENCES club(club_id),
    CONSTRAINT fk_clubmem_student FOREIGN KEY (roll_no) REFERENCES student(roll_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE grievance (
    grievance_id INT NOT NULL AUTO_INCREMENT,
    raised_by_user_id INT NOT NULL,
    outcome_by_user_id INT NULL, -- Can be NULL until resolved
    
    audience ENUM('STUDENT_AFFAIRS', 'HOSTEL', 'ACADEMIC', 'GENERAL'), -- Assumed values based on context
    category VARCHAR(100),
    description TEXT,
    status ENUM('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED'), -- Assumed standard statuses
    outcome TEXT,
    raised_on DATETIME DEFAULT CURRENT_TIMESTAMP,
    closed_on DATETIME NULL,
    
    PRIMARY KEY (grievance_id),
    
    CONSTRAINT fk_grievance_raised_by FOREIGN KEY (raised_by_user_id) REFERENCES user_account(user_id),
    CONSTRAINT fk_grievance_outcome_by FOREIGN KEY (outcome_by_user_id) REFERENCES user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE student_leave_request (
    leave_id INT NOT NULL AUTO_INCREMENT,
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    request_id INT NOT NULL, -- FK to Member 1's approval_request table
    
    from_date DATE,
    to_date DATE,
    reason TEXT,
    
    PRIMARY KEY (leave_id),
    
    CONSTRAINT fk_leave_student FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    CONSTRAINT fk_leave_approval FOREIGN KEY (request_id) REFERENCES approval_request(request_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
 SHOW DATABASES;
 USE nitt_medical;
 CREATE TABLE patient (
    patient_id INT NOT NULL AUTO_INCREMENT,
    
    -- Cross-schema Foreign Keys
    person_id INT NOT NULL,
    roll_no VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL, 
    emp_id VARCHAR(50) NULL,
    dependant_id INT NULL,
    
    category ENUM('STUDENT', 'EMPLOYEE', 'DEPENDANT'), 
    blood_group VARCHAR(10),
    registered_on DATE,
    
    PRIMARY KEY (patient_id),
    
    -- Note: Referencing nitt_core tables explicitly
    CONSTRAINT fk_patient_person FOREIGN KEY (person_id) REFERENCES nitt_core.person(person_id),
    CONSTRAINT fk_patient_student FOREIGN KEY (roll_no) REFERENCES nitt_core.student(roll_no),
    CONSTRAINT fk_patient_employee FOREIGN KEY (emp_id) REFERENCES nitt_core.employee(emp_id),
    CONSTRAINT fk_patient_dependant FOREIGN KEY (dependant_id) REFERENCES nitt_core.dependant(dependant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE medical_staff_profile (
    user_id INT NOT NULL,
    grade ENUM('JUNIOR', 'SENIOR', 'CONSULTANT', 'RESIDENT'), -- Assumed values
    registration_no VARCHAR(100),
    
    PRIMARY KEY (user_id),
    
    CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES nitt_core.user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE medical_visit (
    visit_id INT NOT NULL AUTO_INCREMENT,
    patient_id INT NOT NULL,
    registered_by_user_id INT NOT NULL,
    medical_officer_user_id INT NOT NULL,
    
    vitals JSON,
    complaint TEXT,
    diagnosis TEXT,
    visited_on DATETIME,
    
    PRIMARY KEY (visit_id),
    
    CONSTRAINT fk_visit_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    CONSTRAINT fk_visit_registered_by FOREIGN KEY (registered_by_user_id) REFERENCES nitt_core.user_account(user_id),
    CONSTRAINT fk_visit_officer FOREIGN KEY (medical_officer_user_id) REFERENCES medical_staff_profile(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE prescription_item (
    item_id INT NOT NULL AUTO_INCREMENT,
    visit_id INT NOT NULL,
    dispensed_by_user_id INT NULL, -- Can be NULL until dispensed
    
    medicine VARCHAR(255),
    dose VARCHAR(100),
    days INT,
    dispensed_on DATETIME,
    
    PRIMARY KEY (item_id),
    
    CONSTRAINT fk_presc_visit FOREIGN KEY (visit_id) REFERENCES medical_visit(visit_id),
    CONSTRAINT fk_presc_dispensed_by FOREIGN KEY (dispensed_by_user_id) REFERENCES nitt_core.user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE lab_order (
    lab_order_id INT NOT NULL AUTO_INCREMENT,
    visit_id INT NOT NULL,
    ordered_by_user_id INT NOT NULL,
    
    test_name VARCHAR(255),
    status ENUM('PENDING', 'COMPLETED', 'CANCELLED'), -- Assumed values
    
    PRIMARY KEY (lab_order_id),
    
    CONSTRAINT fk_laborder_visit FOREIGN KEY (visit_id) REFERENCES medical_visit(visit_id),
    CONSTRAINT fk_laborder_user FOREIGN KEY (ordered_by_user_id) REFERENCES nitt_core.user_account(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
USE nitt_medical;

CREATE TABLE lab_result (
    result_id INT NOT NULL AUTO_INCREMENT,
    lab_order_id INT NOT NULL,
    entered_by_user_id INT NOT NULL,
    supersedes_result_id INT NULL, -- NULL if it's the first result
    
    result_value TEXT,
    entered_on DATETIME,
    
    PRIMARY KEY (result_id),
    
    CONSTRAINT fk_result_laborder FOREIGN KEY (lab_order_id) REFERENCES lab_order(lab_order_id),
    CONSTRAINT fk_result_entered_by FOREIGN KEY (entered_by_user_id) REFERENCES nitt_core.user_account(user_id),
    -- Self-referencing Foreign Key
    CONSTRAINT fk_result_supersedes FOREIGN KEY (supersedes_result_id) REFERENCES lab_result(result_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE referral (
    referral_id INT NOT NULL AUTO_INCREMENT,
    visit_id INT NOT NULL,
    
    to_facility VARCHAR(255),
    reason TEXT,
    
    PRIMARY KEY (referral_id),
    
    CONSTRAINT fk_referral_visit FOREIGN KEY (visit_id) REFERENCES medical_visit(visit_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE appointment_slot (
    slot_id INT NOT NULL AUTO_INCREMENT,
    medical_officer_user_id INT NOT NULL,
    patient_id INT NOT NULL,
    
    slot_start DATETIME,
    
    PRIMARY KEY (slot_id),
    
    CONSTRAINT fk_slot_officer FOREIGN KEY (medical_officer_user_id) REFERENCES medical_staff_profile(user_id),
    CONSTRAINT fk_slot_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

USE nitt_medical;

CREATE TABLE declared_history (
    declared_id INT NOT NULL AUTO_INCREMENT,
    patient_id INT NOT NULL,
    verified_by_user_id INT NULL, -- NULL until verified
    
    condition_text TEXT,
    file_ref VARCHAR(255),
    status ENUM('UNVERIFIED', 'VERIFIED', 'REJECTED') DEFAULT 'UNVERIFIED',
    verified_on DATETIME NULL,
    
    PRIMARY KEY (declared_id),
    
    CONSTRAINT fk_history_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    CONSTRAINT fk_history_verified_by FOREIGN KEY (verified_by_user_id) REFERENCES medical_staff_profile(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE fit_certificate (
    cert_id INT NOT NULL AUTO_INCREMENT,
    patient_id INT NOT NULL,
    visit_id INT NOT NULL,
    requested_by_ou_id INT NOT NULL,
    issued_by_user_id INT NULL, -- NULL until issued
    
    purpose VARCHAR(255),
    result ENUM('FIT', 'UNFIT'), -- PDF specifies fit/unfit
    issued_on DATE,
    valid_till DATE,
    
    PRIMARY KEY (cert_id),
    
    CONSTRAINT fk_fitcert_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    CONSTRAINT fk_fitcert_visit FOREIGN KEY (visit_id) REFERENCES medical_visit(visit_id),
    CONSTRAINT fk_fitcert_ou FOREIGN KEY (requested_by_ou_id) REFERENCES nitt_core.org_unit(ou_id),
    CONSTRAINT fk_fitcert_issuer FOREIGN KEY (issued_by_user_id) REFERENCES medical_staff_profile(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE medical_certificate (
    cert_id INT NOT NULL AUTO_INCREMENT,
    patient_id INT NOT NULL,
    visit_id INT NOT NULL,
    issued_by_user_id INT NULL,
    
    from_date DATE,
    to_date DATE,
    issued_on DATE,
    
    PRIMARY KEY (cert_id),
    
    CONSTRAINT fk_medcert_patient FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    CONSTRAINT fk_medcert_visit FOREIGN KEY (visit_id) REFERENCES medical_visit(visit_id),
    CONSTRAINT fk_medcert_issuer FOREIGN KEY (issued_by_user_id) REFERENCES medical_staff_profile(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'nitt_core'
AND table_type = 'BASE TABLE';
USE nitt_core;

-- Check the engine and structure of org_unit
SHOW CREATE TABLE nitt_core.org_unit;
ALTER TABLE nitt_core.org_unit ADD PRIMARY KEY (ou_id);


