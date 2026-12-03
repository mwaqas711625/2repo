Table of Contents
1. Scope (of the project)
2. Functional Requirements and Non-Functional Requirements
3. Use Case Diagram
4. Usage Scenarios
5. Adopted Methodology
6. Work Plan

1. Scope (of the Project)
1.1 Introduction
The AI-Powered Hospital Management System with AI-Assisted Diagnosis and Clinical Decision Support is a web-based application designed to manage hospital operations and provide assistance to doctors through artificial intelligence.

The system will provide a centralized platform for managing hospital departments, staff accounts, doctor profiles, patient records, appointments, laboratory operations, pharmacy inventory, prescriptions and billing.

The proposed system will also include an AI-assisted clinical decision-support module. This module will use a locally running machine learning model, clinical rules and an AI explanation component to analyze authorized clinical information and provide suggestions to doctors.

The system will be developed using Core PHP without any PHP framework, MySQL as the database, HTML, CSS, Bootstrap and JavaScript for the frontend, and Python for local AI processing.
1.2 Objectives of the Project
The main objectives are:
1. To develop a centralized hospital management system.
2. To provide secure authentication for hospital staff.
3. To implement role-based access for different hospital departments.
4. To allow administrators to manage doctor profiles and staff accounts.
5. To maintain patient information and medical records.
6. To manage appointments and doctor availability.
7. To manage laboratory tests and patient test results.
8. To manage pharmacy inventory and prescriptions.
9. To implement an AI-assisted clinical decision-support system.
10. To reduce manual record keeping and improve hospital workflow management.
1.3 Scope of the System
The system will consist of the following modules.

A. Authentication and Administration Module
- Staff login and logout.
- Secure password management.
- User account management.
- Role-based access control.
- Admin dashboard.
- Staff and department management.
- Doctor profile creation and management.
B. Doctor Management Module
- Create doctor profiles.
- Update doctor information.
- View doctor profiles.
- Manage doctor specialties and departments.
- Manage doctor availability.
- Provide a separate doctor dashboard.
- Allow doctors to access their authorized patient records.
C. Patient Management Module
- Register patient information.
- Maintain patient records.
- View patient visit history.
- Maintain diagnosis and prescription records.
- Search and manage patient information.
D. Appointment Management Module
- Manage doctor appointments.
- View doctor availability.
- Register appointments through reception.
- Manage appointment status.
- Maintain appointment history.
E. Laboratory Management Module
- Manage laboratory test information.
- Receive laboratory requests from doctors.
- Record laboratory test results.
- Update test status.
- Make verified results available to authorized doctors.
F. Pharmacy Management Module
- Manage medicine information.
- Maintain medicine inventory.
- View approved prescriptions.
- Dispense prescribed medicines.
- Update stock after dispensing.
- Maintain pharmacy records.
G. AI-Assisted Clinical Decision Support Module
- Receive authorized patient clinical information.
- Analyze symptoms and structured clinical information.
- Apply clinical rules and machine learning.
- Generate possible suggestions and recommendations for doctor review.
- Display warnings and missing information.
- Maintain AI assessment history.
- Allow doctors to accept, modify or reject AI suggestions.
H. Billing and Reporting Module
- Generate patient invoices.
- Maintain payment records.
- Manage billing information.
- Generate hospital operational reports.
1.4 Project Limitations
- The AI system will provide assistance only and will not replace a qualified doctor's judgment.
- The AI module will not automatically confirm a diagnosis or prescribe medicines.
- The AI model will run locally without depending on external AI APIs.
- The initial development phase will focus on authentication, role management and doctor profiles.
- The public patient homepage and direct online appointment booking will be developed in a later phase.
- The system will initially be developed as an academic project and will not be considered a clinically certified medical system.
1.5 Intended Users
User	Responsibilities
Administrator	Manage staff, doctors, departments and system information
Doctor	Manage profile, examine patients, record diagnoses and review AI suggestions
Receptionist	Register patients and manage appointments
Laboratory Staff	Manage laboratory requests and test results
Pharmacy Staff	Manage medicines, prescriptions and inventory
Patient	Patient-facing services planned for a later phase


2. Functional Requirements and Non-Functional Requirements
2.1 Functional Requirements
Functional requirements describe the operations that the system must perform.
ID	Functional Requirement
FR-01	The system shall provide a login interface for authorized hospital staff.
FR-02	The system shall verify user credentials before granting access.
FR-03	The system shall provide logout functionality.
FR-04	The system shall manage user sessions securely.
FR-05	The system shall provide role-based access control.
FR-06	The administrator shall be able to create and manage staff accounts.
FR-07	The administrator shall be able to create doctor profiles.
FR-08	The administrator shall be able to view doctor profiles.
FR-09	The administrator shall be able to update doctor profiles.
FR-10	The administrator shall be able to activate or deactivate doctor accounts.
FR-11	The system shall allow doctors to log in to their own dashboard.
FR-12	The system shall allow doctors to view their own profile.
FR-13	The system shall maintain hospital department information.
FR-14	The system shall allow authorized staff to register and search patient records.
FR-15	The system shall allow receptionists to manage patient appointments.
FR-16	The system shall allow doctors to record patient visits and clinical observations.
FR-17	The system shall allow doctors to record diagnoses and prescriptions.
FR-18	The system shall allow doctors to request laboratory tests.
FR-19	The system shall allow laboratory staff to manage test requests and results.
FR-20	The system shall allow doctors to view available laboratory results.
FR-21	The system shall send authorized clinical information to the local Python AI service.
FR-22	The AI module shall analyze available information using machine learning and clinical rules.
FR-23	The AI module shall return suggestions, warnings and missing-information indicators.
FR-24	The system shall allow doctors to review AI-generated suggestions.
FR-25	The system shall maintain AI assessment and doctor review records.
FR-26	The system shall allow pharmacy staff to manage medicine inventory.
FR-27	The system shall allow pharmacy staff to dispense approved prescriptions.
FR-28	The system shall update medicine stock after dispensing.
FR-29	The system shall maintain patient billing and payment information.
FR-30	The system shall generate basic operational reports.
FR-31	The system shall maintain audit records of important activities.
FR-32	The system shall support public doctor information and online appointment requests in a later implementation phase.

2.2 Non-Functional Requirements
Non-functional requirements describe the quality, performance, security and usability expectations of the system.
ID	Non-Functional Requirement
NFR-01	Security: The system shall protect user accounts using secure password hashing.
NFR-02	Authentication: Only authorized users shall be allowed to access protected system pages.
NFR-03	Authorization: Users shall only access the modules and information permitted by their roles.
NFR-04	Privacy: Patient medical information shall not be publicly accessible.
NFR-05	Performance: The system should respond efficiently to normal staff operations.
NFR-06	Reliability: The system shall maintain accurate records and handle errors without corrupting stored information.
NFR-07	Usability: The interface shall be simple, understandable and easy to navigate.
NFR-08	Compatibility: The system shall support modern web browsers such as Chrome, Edge and Firefox.
NFR-09	Maintainability: The system shall use a modular structure to make future updates easier.
NFR-10	Scalability: The system shall support the addition of more users, departments and hospital records.
NFR-11	Data Integrity: The system shall maintain correct relationships between patients, doctors, appointments and medical records.
NFR-12	Backup: The database shall support backup and restoration.
NFR-13	AI Safety: AI suggestions shall be advisory and shall require doctor review.
NFR-14	Availability: The normal hospital management functions shall remain usable if the local AI service is temporarily unavailable.
NFR-15	Portability: The system shall be deployable in a local Apache, PHP and MySQL environment.
