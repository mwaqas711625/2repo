-- AI-Powered Hospital Management System
-- MySQL 8.0+ | InnoDB | utf8mb4
-- Import this file into phpMyAdmin or run it with the MySQL client.
-- Review clinical rules, privacy controls, and local deployment security before production use.

CREATE DATABASE IF NOT EXISTS hms_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hms_db;

-- Non-destructive starter script: existing tables are not dropped.

CREATE TABLE IF NOT EXISTS departments (
    department_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(190) NULL UNIQUE,
    phone VARCHAR(30) NULL,
    password_hash VARCHAR(255) NOT NULL,
    account_status ENUM('active','inactive','locked') NOT NULL DEFAULT 'active',
    last_login_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS roles (
    role_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_roles (
    user_id BIGINT UNSIGNED NOT NULL,
    role_id SMALLINT UNSIGNED NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS patients (
    patient_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    patient_number VARCHAR(30) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    date_of_birth DATE NULL,
    sex ENUM('female','male','other','undisclosed') NULL,
    phone VARCHAR(30) NOT NULL,
    email VARCHAR(190) NULL,
    address VARCHAR(500) NULL,
    emergency_contact_name VARCHAR(150) NULL,
    emergency_contact_phone VARCHAR(30) NULL,
    registration_source ENUM('online','receptionist','admin') NOT NULL,
    registered_by BIGINT UNSIGNED NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_patients_name (full_name),
    INDEX idx_patients_phone (phone),
    CONSTRAINT fk_patients_registered_by FOREIGN KEY (registered_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS doctors (
    doctor_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    department_id BIGINT UNSIGNED NULL,
    license_number VARCHAR(100) NULL UNIQUE,
    specialty VARCHAR(120) NOT NULL,
    qualification VARCHAR(255) NULL,
    consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    biography TEXT NULL,
    is_publicly_listed BOOLEAN NOT NULL DEFAULT TRUE,
    is_accepting_appointments BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_doctors_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_doctors_department FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS doctor_schedules (
    schedule_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    doctor_id BIGINT UNSIGNED NOT NULL,
    weekday TINYINT UNSIGNED NOT NULL COMMENT '1=Monday ... 7=Sunday',
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    slot_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 20,
    effective_from DATE NULL,
    effective_to DATE NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_schedule_weekday CHECK (weekday BETWEEN 1 AND 7),
    CONSTRAINT chk_schedule_time CHECK (end_time > start_time),
    CONSTRAINT fk_schedule_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    INDEX idx_schedule_doctor_day (doctor_id, weekday, is_active)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointment_slots (
    slot_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    doctor_id BIGINT UNSIGNED NOT NULL,
    starts_at DATETIME NOT NULL,
    ends_at DATETIME NOT NULL,
    slot_status ENUM('available','booked','blocked') NOT NULL DEFAULT 'available',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_doctor_slot_start (doctor_id, starts_at),
    CONSTRAINT chk_slot_time CHECK (ends_at > starts_at),
    CONSTRAINT fk_slots_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    INDEX idx_slots_availability (doctor_id, slot_status, starts_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointments (
    appointment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_reference VARCHAR(40) NOT NULL UNIQUE,
    patient_id BIGINT UNSIGNED NOT NULL,
    doctor_id BIGINT UNSIGNED NOT NULL,
    slot_id BIGINT UNSIGNED NOT NULL,
    booking_source ENUM('online','receptionist') NOT NULL,
    status ENUM('pending','confirmed','cancelled','checked_in','completed','no_show') NOT NULL DEFAULT 'pending',
    reason_for_visit VARCHAR(500) NULL,
    booked_by BIGINT UNSIGNED NULL COMMENT 'Receptionist/admin user; NULL for public online booking',
    active_slot_id BIGINT UNSIGNED GENERATED ALWAYS AS
      (CASE WHEN status IN ('pending','confirmed','checked_in') THEN slot_id ELSE NULL END) STORED,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_appointment_active_slot (active_slot_id),
    INDEX idx_appointments_patient_date (patient_id, created_at),
    INDEX idx_appointments_doctor_status (doctor_id, status),
    CONSTRAINT fk_appointments_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_appointments_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    CONSTRAINT fk_appointments_slot FOREIGN KEY (slot_id) REFERENCES appointment_slots(slot_id),
    CONSTRAINT fk_appointments_booked_by FOREIGN KEY (booked_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointment_logs (
    log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT UNSIGNED NOT NULL,
    changed_by BIGINT UNSIGNED NULL,
    old_status VARCHAR(30) NULL,
    new_status VARCHAR(30) NOT NULL,
    note VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_logs_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    CONSTRAINT fk_appt_logs_user FOREIGN KEY (changed_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS visits (
    visit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT UNSIGNED NULL UNIQUE,
    patient_id BIGINT UNSIGNED NOT NULL,
    doctor_id BIGINT UNSIGNED NOT NULL,
    visit_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    chief_complaint TEXT NULL,
    clinical_notes TEXT NULL,
    visit_status ENUM('open','in_progress','completed','cancelled') NOT NULL DEFAULT 'open',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_visits_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    CONSTRAINT fk_visits_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_visits_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    INDEX idx_visits_patient_date (patient_id, visit_datetime)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS clinical_observations (
    observation_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visit_id BIGINT UNSIGNED NOT NULL,
    recorded_by BIGINT UNSIGNED NOT NULL,
    observation_type VARCHAR(80) NOT NULL COMMENT 'e.g. vital sign or examination finding',
    observation_name VARCHAR(100) NOT NULL,
    observation_value VARCHAR(255) NOT NULL,
    unit VARCHAR(30) NULL,
    observed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_observations_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_observations_user FOREIGN KEY (recorded_by) REFERENCES users(user_id),
    INDEX idx_observations_visit (visit_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS diagnoses (
    diagnosis_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visit_id BIGINT UNSIGNED NOT NULL,
    doctor_id BIGINT UNSIGNED NOT NULL,
    diagnosis_text VARCHAR(500) NOT NULL,
    diagnosis_code VARCHAR(30) NULL,
    diagnosis_type ENUM('provisional','confirmed','differential') NOT NULL DEFAULT 'provisional',
    notes TEXT NULL,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_diagnoses_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_diagnoses_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    INDEX idx_diagnoses_visit (visit_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS prescriptions (
    prescription_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visit_id BIGINT UNSIGNED NOT NULL,
    doctor_id BIGINT UNSIGNED NOT NULL,
    status ENUM('draft','approved','cancelled') NOT NULL DEFAULT 'draft',
    instructions TEXT NULL,
    approved_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_prescriptions_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_prescriptions_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    INDEX idx_prescriptions_visit_status (visit_id, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS medicines (
    medicine_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    medicine_name VARCHAR(180) NOT NULL,
    generic_name VARCHAR(180) NULL,
    strength VARCHAR(80) NULL,
    dosage_form VARCHAR(80) NULL,
    unit_of_measure VARCHAR(40) NOT NULL DEFAULT 'unit',
    reorder_level DECIMAL(12,2) NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_medicines_name (medicine_name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS prescription_items (
    prescription_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    prescription_id BIGINT UNSIGNED NOT NULL,
    medicine_id BIGINT UNSIGNED NOT NULL,
    dose VARCHAR(100) NULL,
    frequency VARCHAR(100) NULL,
    duration VARCHAR(100) NULL,
    quantity DECIMAL(12,2) NOT NULL,
    instructions VARCHAR(500) NULL,
    CONSTRAINT fk_rx_items_prescription FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id),
    CONSTRAINT fk_rx_items_medicine FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_tests (
    lab_test_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    test_name VARCHAR(180) NOT NULL UNIQUE,
    description VARCHAR(500) NULL,
    specimen_type VARCHAR(100) NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_orders (
    lab_order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visit_id BIGINT UNSIGNED NOT NULL,
    ordered_by BIGINT UNSIGNED NOT NULL,
    order_status ENUM('requested','in_progress','partially_completed','completed','cancelled') NOT NULL DEFAULT 'requested',
    clinical_notes TEXT NULL,
    ordered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lab_orders_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_lab_orders_user FOREIGN KEY (ordered_by) REFERENCES users(user_id),
    INDEX idx_lab_orders_status (order_status, ordered_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_order_items (
    lab_order_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    lab_order_id BIGINT UNSIGNED NOT NULL,
    lab_test_id BIGINT UNSIGNED NOT NULL,
    item_status ENUM('requested','in_progress','completed','cancelled') NOT NULL DEFAULT 'requested',
    CONSTRAINT fk_lab_items_order FOREIGN KEY (lab_order_id) REFERENCES lab_orders(lab_order_id),
    CONSTRAINT fk_lab_items_test FOREIGN KEY (lab_test_id) REFERENCES lab_tests(lab_test_id),
    UNIQUE KEY uq_order_test (lab_order_id, lab_test_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_results (
    lab_result_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    lab_order_item_id BIGINT UNSIGNED NOT NULL UNIQUE,
    entered_by BIGINT UNSIGNED NOT NULL,
    result_text TEXT NULL,
    result_value VARCHAR(255) NULL,
    unit VARCHAR(40) NULL,
    reference_range VARCHAR(120) NULL,
    report_file_path VARCHAR(500) NULL,
    verified_at DATETIME NULL,
    result_status ENUM('draft','verified','amended') NOT NULL DEFAULT 'draft',
    entered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lab_results_item FOREIGN KEY (lab_order_item_id) REFERENCES lab_order_items(lab_order_item_id),
    CONSTRAINT fk_lab_results_user FOREIGN KEY (entered_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_model_versions (
    model_version_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    model_name VARCHAR(120) NOT NULL,
    version_label VARCHAR(60) NOT NULL,
    model_file_reference VARCHAR(500) NULL,
    validation_notes TEXT NULL,
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_model_version (model_name, version_label)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_assessments (
    ai_assessment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visit_id BIGINT UNSIGNED NOT NULL,
    requested_by BIGINT UNSIGNED NOT NULL,
    model_version_id BIGINT UNSIGNED NULL,
    input_snapshot JSON NOT NULL,
    model_output JSON NULL,
    rule_warnings JSON NULL,
    explanation TEXT NULL,
    assessment_status ENUM('queued','completed','failed','needs_more_information') NOT NULL DEFAULT 'queued',
    requires_doctor_review BOOLEAN NOT NULL DEFAULT TRUE,
    error_summary VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME NULL,
    CONSTRAINT fk_ai_assessment_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_ai_assessment_user FOREIGN KEY (requested_by) REFERENCES users(user_id),
    CONSTRAINT fk_ai_assessment_model FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(model_version_id),
    INDEX idx_ai_assessment_visit_date (visit_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_reviews (
    ai_review_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ai_assessment_id BIGINT UNSIGNED NOT NULL,
    reviewed_by BIGINT UNSIGNED NOT NULL COMMENT 'Doctor user account',
    review_decision ENUM('accepted_as_reference','modified','rejected','unable_to_assess') NOT NULL,
    doctor_notes TEXT NULL,
    reviewed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ai_reviews_assessment FOREIGN KEY (ai_assessment_id) REFERENCES ai_assessments(ai_assessment_id),
    CONSTRAINT fk_ai_reviews_user FOREIGN KEY (reviewed_by) REFERENCES users(user_id),
    INDEX idx_ai_reviews_assessment (ai_assessment_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_transactions (
    inventory_transaction_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    medicine_id BIGINT UNSIGNED NOT NULL,
    transaction_type ENUM('opening_stock','purchase','dispense','adjustment','return','expiry_writeoff') NOT NULL,
    quantity_change DECIMAL(12,2) NOT NULL COMMENT 'Positive adds stock; negative removes stock',
    unit_cost DECIMAL(10,2) NULL,
    reference_note VARCHAR(255) NULL,
    recorded_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inventory_medicine FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id),
    CONSTRAINT fk_inventory_user FOREIGN KEY (recorded_by) REFERENCES users(user_id),
    INDEX idx_inventory_medicine_date (medicine_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dispensing_records (
    dispensing_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    prescription_id BIGINT UNSIGNED NOT NULL,
    dispensed_by BIGINT UNSIGNED NOT NULL,
    dispensed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes VARCHAR(500) NULL,
    CONSTRAINT fk_dispensing_prescription FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id),
    CONSTRAINT fk_dispensing_user FOREIGN KEY (dispensed_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dispensing_items (
    dispensing_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dispensing_id BIGINT UNSIGNED NOT NULL,
    prescription_item_id BIGINT UNSIGNED NOT NULL,
    quantity_dispensed DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_disp_items_record FOREIGN KEY (dispensing_id) REFERENCES dispensing_records(dispensing_id),
    CONSTRAINT fk_disp_items_rx_item FOREIGN KEY (prescription_item_id) REFERENCES prescription_items(prescription_item_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS invoices (
    invoice_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(40) NOT NULL UNIQUE,
    patient_id BIGINT UNSIGNED NOT NULL,
    visit_id BIGINT UNSIGNED NULL,
    created_by BIGINT UNSIGNED NOT NULL,
    invoice_status ENUM('draft','issued','partially_paid','paid','void') NOT NULL DEFAULT 'draft',
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    issued_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_invoice_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_invoice_visit FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    CONSTRAINT fk_invoice_user FOREIGN KEY (created_by) REFERENCES users(user_id),
    INDEX idx_invoice_patient_date (patient_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS invoice_items (
    invoice_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT UNSIGNED NOT NULL,
    item_type ENUM('consultation','laboratory','medicine','other') NOT NULL,
    description VARCHAR(255) NOT NULL,
    quantity DECIMAL(12,2) NOT NULL DEFAULT 1,
    unit_price DECIMAL(12,2) NOT NULL DEFAULT 0,
    line_total DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_invoice_items_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
    payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT UNSIGNED NOT NULL,
    received_by BIGINT UNSIGNED NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_method ENUM('cash','card','bank_transfer','other') NOT NULL,
    payment_reference VARCHAR(120) NULL,
    payment_status ENUM('received','refunded','void') NOT NULL DEFAULT 'received',
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id),
    CONSTRAINT fk_payments_user FOREIGN KEY (received_by) REFERENCES users(user_id),
    INDEX idx_payments_invoice (invoice_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
    audit_log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(80) NOT NULL,
    entity_id BIGINT UNSIGNED NULL,
    ip_address VARCHAR(45) NULL,
    details JSON NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    INDEX idx_audit_entity (entity_type, entity_id),
    INDEX idx_audit_user_date (user_id, created_at)
) ENGINE=InnoDB;

-- Initial roles. Create real user accounts separately and store password_hash() output.
INSERT IGNORE INTO roles (role_name, description) VALUES
('admin', 'System and hospital administrator'),
('receptionist', 'Patient registration and appointment booking'),
('doctor', 'Clinical examination and decision review'),
('laboratory', 'Laboratory orders and result entry'),
('pharmacy', 'Medicine inventory and dispensing');

-- Suggested departments; customize to the hospital.
INSERT IGNORE INTO departments (department_name, description) VALUES
('General Medicine', 'General physician services'),
('Cardiology', 'Heart and cardiovascular services'),
('Laboratory', 'Diagnostic laboratory services'),
('Pharmacy', 'Medicine dispensing and inventory');

-- IMPORTANT BOOKING TRANSACTION:
-- 1. Start transaction.
-- 2. SELECT the requested appointment_slots row FOR UPDATE.
-- 3. Confirm slot_status='available' and doctor is accepting appointments.
-- 4. Create/find patient record.
-- 5. Insert appointment (online => pending; receptionist => confirmed).
-- 6. Update appointment_slots.slot_status='booked'.
-- 7. Insert appointment_logs.
-- 8. Commit. Roll back on any error.
--
-- On cancellation, update appointment status='cancelled' and set the slot
-- back to 'available' in the SAME transaction. The generated active_slot_id
-- unique key prevents two active appointments from using the same slot.
--
-- Keep Python AI service away from direct database writes. PHP validates
-- and stores AI request/response records in ai_assessments.
