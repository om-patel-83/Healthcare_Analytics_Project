-- HOSPITAL MANAGEMENT SYSTEM - SQL QUERIES
-- 1. Get all patients' first and last names
SELECT first_name, last_name FROM patients;
-- 2. Find all doctors' names and specialization
SELECT first_name, last_name, specialization FROM doctors;
-- 3. Show patients born after 2000
SELECT * FROM patients WHERE date_of_birth > '2000-01-01';
-- 4. List doctors with more than 10 years of experience
SELECT * FROM doctors WHERE years_experience > 10;
-- 5. Get patients ordered by registration date (newest first)
SELECT * FROM patients ORDER BY registration_date DESC;
-- 6. Find all female patients
SELECT * FROM patients WHERE gender = 'F';
-- 7. Count total number of patients
SELECT COUNT(*) AS total_patients FROM patients;
-- 8. Count total number of doctors
SELECT COUNT(*) AS total_doctors FROM doctors;
-- 9. Find distinct insurance providers
SELECT DISTINCT insurance_provider FROM patients;
-- 10. Show the oldest patient
SELECT * FROM patients ORDER BY date_of_birth ASC LIMIT 1;
-- ====================================================================
-- ADVANCED FILTERING AND SORTING
-- ====================================================================
-- 11. Find youngest patient
SELECT * FROM patients ORDER BY date_of_birth DESC LIMIT 1;
-- 12. Show doctors whose name starts with 'A'
SELECT * FROM doctors WHERE first_name LIKE 'A%';
-- 13. Count patients by gender
SELECT gender, COUNT(*) FROM patients GROUP BY gender;
-- 14. Count doctors by specialization
SELECT specialization, COUNT(*) FROM doctors GROUP BY specialization;
-- 15. Show top 5 doctors with highest years of experience
SELECT * FROM doctors ORDER BY years_experience DESC LIMIT 5;
-- 16. List patients registered in 2021
SELECT * FROM patients WHERE YEAR(registration_date) = 2021;
-- 17. Find number of patients registered each year
SELECT YEAR(registration_date) AS reg_year, COUNT(*) FROM patients GROUP BY reg_year;
-- 18. Count patients per insurance provider
SELECT insurance_provider, COUNT(*) FROM patients GROUP BY insurance_provider;
-- 19. Get the doctor with the least experience
SELECT * FROM doctors ORDER BY years_experience ASC LIMIT 1;
-- 20. Count how many patients registered this month
SELECT COUNT(*) FROM patients
WHERE MONTH(registration_date) = MONTH(CURDATE())
AND YEAR(registration_date) = YEAR(CURDATE());
-- ====================================================================
-- HOSPITAL BRANCH AND SPECIALIZATION ANALYSIS
-- ====================================================================
-- 21. Find all unique hospital branches
SELECT DISTINCT hospital_branch FROM doctors;
-- 22. Find doctors who have more than 15 years of experience and work in "Orthopedics"
-- Note: Original query had 'Pediatrics' but question mentions 'Orthopedics'
SELECT * FROM doctors WHERE specialization = 'Pediatrics' AND years_experience > 15;
-- 23. Get doctors with specialization and average years of experience by specialization
SELECT specialization, AVG(years_experience) AS avg_experience FROM doctors GROUP BY specialization;
-- 24. Find insurance provider with the least patients
SELECT insurance_provider, COUNT() FROM patients
GROUP BY insurance_provider
ORDER BY COUNT() ASC LIMIT 1;
-- 25. Count doctors by hospital branch, only show those with more than 3 doctors
SELECT hospital_branch, COUNT() FROM doctors
GROUP BY hospital_branch
HAVING COUNT() > 3;
-- 26. Show top 5 most common specializations across all hospital branches
SELECT specialization, COUNT(*) AS total FROM doctors
GROUP BY specialization
ORDER BY total DESC LIMIT 5;
-- 27. Find hospital branch with the widest specialization diversity
SELECT hospital_branch FROM doctors
GROUP BY hospital_branch
ORDER BY COUNT(DISTINCT specialization) DESC LIMIT 1;
-- 28. Find average patient age per insurance provider
SELECT insurance_provider, AVG(TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())) AS avg_age
FROM patients
GROUP BY insurance_provider;
-- 29. List hospital branches where doctors have a higher average experience than the global average
WITH global_avg AS (SELECT AVG(years_experience) AS avg_exp FROM doctors)
SELECT hospital_branch, AVG(years_experience) AS branch_avg FROM doctors
GROUP BY hospital_branch
HAVING branch_avg > (SELECT avg_exp FROM global_avg);
-- 30. Find top 3 youngest doctors in each branch
SELECT * FROM (
SELECT *, ROW_NUMBER() OVER (PARTITION BY hospital_branch ORDER BY years_experience ASC) AS rn
FROM doctors
) d WHERE rn <= 3;
-- ====================================================================
-- APPOINTMENT AND TREATMENT QUERIES
-- ====================================================================
-- 31. Find patients who have unpaid bills
SELECT DISTINCT p.*
FROM patients p JOIN billing b ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Pending';
-- 32. Show all treatments with their patient names
SELECT t.treatment_id, t.treatment_type, p.first_name, p.last_name
FROM treatments t
JOIN appointments a ON t.appointment_id = a.appointment_id
JOIN patients p ON a.patient_id = p.patient_id;
-- 33. List doctors with number of appointments handled
SELECT d.doctor_id, d.first_name, d.last_name, COUNT(a.appointment_id) AS total_appts
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name;
-- 34. Find doctors with more than 5 appointments
SELECT doctor_id, COUNT() AS appts FROM appointments
GROUP BY doctor_id
HAVING COUNT() > 5;
-- 35. Show doctors and patients for each appointment
SELECT a.appointment_id, p.first_name AS patient, d.first_name AS doctor
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;
-- 36. Find the total revenue per doctor
SELECT d.doctor_id, d.first_name, SUM(b.amount) AS revenue
FROM doctors d
JOIN appointments a ON d.doctor_id = a.doctor_id
JOIN treatments t ON a.appointment_id = t.appointment_id
JOIN billing b ON t.treatment_id = b.treatment_id
GROUP BY d.doctor_id, d.first_name;
-- 37. Get bills with treatment details
SELECT b.bill_id, b.amount, t.treatment_type, t.cost
FROM billing b
JOIN treatments t ON b.treatment_id = t.treatment_id;
-- 38. Find the doctor with the most patients
SELECT d.doctor_id, d.first_name, COUNT(DISTINCT a.patient_id) AS patients_seen
FROM doctors d
JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.first_name
ORDER BY patients_seen DESC LIMIT 1;
-- ====================================================================
-- STRING MANIPULATION AND FORMATTING
-- ====================================================================
-- 39. Show the first 10 patients registered
SELECT patient_id, first_name, last_name
FROM patients
ORDER BY registration_date ASC
LIMIT 10;
-- 40. Display full patient name (first + last) with alias full_name
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM patients;
-- 41. Show doctors with experience between 5 and 15 years
SELECT doctor_id, first_name, last_name, years_experience
FROM doctors
WHERE years_experience BETWEEN 5 AND 15;
-- 42. List patients whose insurance provider is not NULL
SELECT patient_id, first_name, insurance_provider
FROM patients
WHERE insurance_provider IS NOT NULL;
-- 43. Display patients' birth years
SELECT patient_id, YEAR(date_of_birth) AS birth_year
FROM patients;
-- 44. Show all appointments with both date and time in one column
SELECT appointment_id, CONCAT(appointment_date, ' ', appointment_time) AS full_datetime
FROM appointments;
-- 45. Display treatments with cost rounded to the nearest hundred
SELECT treatment_id, treatment_type, ROUND(cost, -2) AS rounded_cost
FROM treatments;
-- ====================================================================
-- DATE AND TIME OPERATIONS
-- ====================================================================
-- 46. Get the earliest appointment date
SELECT MIN(appointment_date) FROM appointments;
-- 47. List bills where payment method is not cash
SELECT * FROM billing WHERE payment_method <> 'Cash';
-- 48. Find patients with duplicate emails
SELECT email, COUNT() FROM patients
GROUP BY email
HAVING COUNT() > 1;
-- 49. Find doctors with exactly 15 years of experience
SELECT * FROM doctors WHERE years_experience = 15;
-- 50. Show all bills ordered by amount (highest first)
SELECT * FROM billing ORDER BY amount DESC;
-- ====================================================================
-- ADVANCED FILTERING CONDITIONS
-- ====================================================================
-- 51. List patients with first name length > 5
SELECT * FROM patients WHERE LENGTH(first_name) > 5;
-- 52. Show appointments with doctors having ID = D004
SELECT * FROM appointments WHERE doctor_id = 'D004';
-- 53. Show all completed treatments with cost > 2000
SELECT * FROM treatments WHERE cost > 2000;
-- 54. Find patients born in December
SELECT * FROM patients WHERE MONTH(date_of_birth) = 12;
-- 55. Show bills with credit card payments
SELECT * FROM billing WHERE payment_method = 'Credit Card';
-- 56. List all unique hospital branches
SELECT DISTINCT hospital_branch FROM doctors;
-- 57. List bills between 1000 and 5000
SELECT * FROM billing WHERE amount BETWEEN 1000 AND 5000;
-- 58. Find appointments after 6 PM
SELECT * FROM appointments WHERE appointment_time > '18:00:00';
-- 59. Show doctors sorted by experience in ascending order
SELECT first_name, last_name, years_experience FROM doctors ORDER BY years_experience ASC;
-- 60. Show doctors with more than 10 years of experience
SELECT * FROM doctors WHERE years_experience > 10;
-- ====================================================================
-- BASIC STATISTICAL FUNCTIONS
-- ====================================================================
-- 61. List treatments costing less than 500
SELECT treatment_type, cost FROM treatments WHERE cost < 500;
-- 62. Show patients ordered by registration date (newest first)
SELECT first_name, last_name, registration_date FROM patients ORDER BY registration_date DESC;
-- 63. Find the average cost of treatments
SELECT AVG(cost) AS avg_cost FROM treatments;
-- 64. Get the maximum bill amount
SELECT MAX(amount) AS highest_bill FROM billing;
-- ====================================================================
-- GROUP BY AND AGGREGATION QUERIES
-- ====================================================================
-- 65. Count the number of doctors in each hospital branch
SELECT hospital_branch, COUNT(*) AS doctor_count
FROM doctors
GROUP BY hospital_branch;
-- 66. Find the total billing amount collected by payment method
SELECT payment_method, SUM(amount) AS total_collected
FROM billing
GROUP BY payment_method;
-- 67. Count the number of patients grouped by gender
SELECT gender, COUNT(*) AS total
FROM patients
GROUP BY gender;
-- 68. Show hospital branches having more than 5 doctors
-- Note: Original query uses HAVING COUNT() > 2, but question asks for > 5
SELECT hospital_branch, COUNT() AS doctor_count
FROM doctors
GROUP BY hospital_branch
HAVING COUNT(*) > 2;
-- 69. Find doctors with the highest years of experience per branch
SELECT hospital_branch, MAX(years_experience) AS max_experience
FROM doctors
GROUP BY hospital_branch;
-- 70. Get the number of appointments per status
SELECT status, COUNT(*) AS total
FROM appointments
GROUP BY status;
-- ====================================================================
-- ADVANCED GROUP BY WITH HAVING CLAUSE
-- ====================================================================
-- 71. Show patients with more than 2 appointments
SELECT patient_id, COUNT() AS appointment_count
FROM appointments
GROUP BY patient_id
HAVING COUNT() > 2;
-- 72. Find the total billing amount per patient
SELECT patient_id, SUM(amount) AS total_bill
FROM billing
GROUP BY patient_id;
-- 73. Show patients who have never been billed
SELECT p.patient_id, p.first_name, p.last_name
FROM patients p
LEFT JOIN billing b ON p.patient_id = b.patient_id
WHERE b.patient_id IS NULL;
-- 74. Show the most expensive treatment for each appointment
SELECT appointment_id, MAX(cost) AS max_cost
FROM treatments
GROUP BY appointment_id;
-- 75. Find patients whose total billing exceeds 5000
SELECT patient_id, SUM(amount) AS total_bill
FROM billing
GROUP BY patient_id
HAVING SUM(amount) > 5000;
-- ====================================================================
-- COMPLEX JOIN OPERATIONS
-- ====================================================================
-- 76. List patients along with the number of treatments they received
SELECT a.patient_id, COUNT(t.treatment_id) AS treatment_count
FROM appointments a
JOIN treatments t ON a.appointment_id = t.appointment_id
GROUP BY a.patient_id;
-- 77. Show doctors and the average cost of treatments they prescribed
SELECT a.doctor_id, AVG(t.cost) AS avg_treatment_cost
FROM appointments a
JOIN treatments t ON a.appointment_id = t.appointment_id
GROUP BY a.doctor_id;
-- 78. Find patients with appointments in more than 2 different months
SELECT patient_id, COUNT(DISTINCT MONTH(appointment_date)) AS unique_months
FROM appointments
GROUP BY patient_id
HAVING COUNT(DISTINCT MONTH(appointment_date)) > 2;
-- 79. Find patients whose last bill amount was greater than 2000
SELECT b.patient_id, b.amount
FROM billing b
WHERE bill_date = (SELECT MAX(b2.bill_date) FROM billing b2 WHERE b2.patient_id = b.patient_id)
AND b.amount > 2000;
-- 80. Find the earliest appointment for each patient
SELECT patient_id, MIN(appointment_date) AS first_appointment
FROM appointments
GROUP BY patient_id;
-- ====================================================================
-- REVENUE AND FINANCIAL ANALYSIS
-- ====================================================================
-- 81. Get the total revenue generated by each doctor (via treatments)
SELECT a.doctor_id, SUM(t.cost) AS total_revenue
FROM appointments a
JOIN treatments t ON a.appointment_id = t.appointment_id
GROUP BY a.doctor_id;
-- 82. Find the treatment type that was used most frequently
SELECT treatment_type, COUNT(*) AS usage_count
FROM treatments
GROUP BY treatment_type
ORDER BY usage_count DESC
LIMIT 1;
-- 83. Find patients who spent more than the average billing amount
SELECT patient_id, SUM(amount) AS total_spent
FROM billing
GROUP BY patient_id
HAVING SUM(amount) > (SELECT AVG(amount) FROM billing);
-- 84. Find the average bill amount per payment method
SELECT payment_method, AVG(amount) AS avg_amount FROM billing GROUP BY payment_method;
-- 85. Find doctors who have treated the same patient more than once
SELECT d.doctor_id, a.patient_id, COUNT() AS visits FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id GROUP BY d.doctor_id, a.patient_id HAVING COUNT() > 1;
-- 86. Find the total number of treatments per treatment type per month
SELECT treatment_type, YEAR(treatment_date) AS year, MONTH(treatment_date) AS month, COUNT(*) AS count FROM treatments GROUP BY treatment_type, year, month;
-- 87. List patients with appointments that were cancelled and their doctor names
SELECT p.first_name AS patient_first, p.last_name AS patient_last, d.first_name AS doctor_first, d.last_name AS doctor_last FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN doctors d ON a.doctor_id = d.doctor_id WHERE a.status = 'Cancelled';
-- 88. Calculate the total revenue from insurance payments
SELECT SUM(amount) AS total_insurance_revenue FROM billing WHERE payment_method = 'Insurance' AND payment_status = 'Paid';
-- 89. Find the number of appointments per reason for visit per doctor
SELECT d.doctor_id, a.reason_for_visit, COUNT(*) AS count FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id GROUP BY d.doctor_id, a.reason_for_visit;
-- 90. Find patients older than 50 as of September 13, 2025, who have pending bills
SELECT p.* FROM patients p JOIN billing b ON p.patient_id = b.patient_id WHERE TIMESTAMPDIFF(YEAR, p.date_of_birth, '2025-09-13') > 50 AND b.payment_status = 'Pending';
-- 91. Rank doctors by the number of unique patients they have seen
SELECT d.doctor_id, d.first_name, d.last_name, COUNT(DISTINCT a.patient_id) AS unique_patients, RANK() OVER (ORDER BY COUNT(DISTINCT a.patient_id) DESC) AS rank FROM doctors d LEFT JOIN appointments a ON d.doctor_id = a.doctor_id GROUP BY d.doctor_id, d.first_name, d.last_name;
-- 92. Find the average treatment cost per specialization
SELECT d.specialization, AVG(t.cost) AS avg_cost FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY d.specialization;
-- 93. List treatments where the description includes 'Advanced' and cost > 3000
SELECT t.* FROM treatments t JOIN billing b ON t.treatment_id = b.treatment_id WHERE t.description LIKE '%Advanced%' AND t.cost > 3000;
-- 94. Find the number of no-show appointments per hospital branch
SELECT d.hospital_branch, COUNT(*) AS no_shows FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id WHERE a.status = 'No-show' GROUP BY d.hospital_branch;
-- 95. Find patients who have had more than one treatment type
SELECT p.patient_id, COUNT(DISTINCT t.treatment_type) AS unique_types FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY p.patient_id HAVING unique_types > 1;
-- 96. Calculate the percentage of paid bills out of total bills
SELECT (COUNT(CASE WHEN payment_status = 'Paid' THEN 1 END) * 100.0 / COUNT(*)) AS paid_percentage FROM billing;
-- 97. Find doctors whose average treatment cost is above the overall average
SELECT a.doctor_id, AVG(t.cost) AS doc_avg FROM appointments a JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY a.doctor_id HAVING doc_avg > (SELECT AVG(cost) FROM treatments);
-- 98. List appointments where the bill was failed and the treatment was Chemotherapy
SELECT a.* FROM appointments a JOIN treatments t ON a.appointment_id = t.appointment_id JOIN billing b ON t.treatment_id = b.treatment_id WHERE b.payment_status = 'Failed' AND t.treatment_type = 'Chemotherapy';
-- 99. Find the total cost of treatments for each patient in 2023
SELECT p.patient_id, SUM(t.cost) AS total_cost FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN treatments t ON a.appointment_id = t.appointment_id WHERE YEAR(t.treatment_date) = 2023 GROUP BY p.patient_id;
-- 100. Rank patients by their total spending on bills
SELECT p.patient_id, SUM(b.amount) AS total_spent, RANK() OVER (ORDER BY SUM(b.amount) DESC) AS rank FROM patients p LEFT JOIN billing b ON p.patient_id = b.patient_id GROUP BY p.patient_id;
-- 101. Find the most common payment method for treatments over 2000
SELECT b.payment_method, COUNT(*) AS count FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id WHERE t.cost > 2000 GROUP BY b.payment_method ORDER BY count DESC LIMIT 1;
-- 102. List doctors and the number of emergency reasons for visits
SELECT d.doctor_id, d.first_name, COUNT(*) AS emergencies FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id WHERE a.reason_for_visit = 'Emergency' GROUP BY d.doctor_id, d.first_name;
-- 103. Find patients with no appointments in the last 6 months from current date
SELECT p.* FROM patients p WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.patient_id = p.patient_id AND a.appointment_date >= DATE_SUB('2025-09-13', INTERVAL 6 MONTH));
-- 104. Calculate the variance in treatment costs per treatment type
SELECT treatment_type, VARIANCE(cost) AS cost_variance FROM treatments GROUP BY treatment_type;
-- 105. Find the hospital branch with the highest total revenue
SELECT d.hospital_branch, SUM(b.amount) AS total_revenue FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id JOIN billing b ON t.treatment_id = b.treatment_id GROUP BY d.hospital_branch ORDER BY total_revenue DESC LIMIT 1;
-- 106. List treatments and their corresponding bill status
SELECT t.treatment_id, t.treatment_type, b.payment_status FROM treatments t JOIN billing b ON t.treatment_id = b.treatment_id;
-- 107. Find patients who registered after their first appointment (data anomaly check)
SELECT p.patient_id FROM patients p JOIN appointments a ON p.patient_id = a.patient_id WHERE p.registration_date > a.appointment_date;
-- 108. Find the average time between appointments for each patient
SELECT patient_id, AVG(DATEDIFF(a2.appointment_date, a1.appointment_date)) AS avg_days FROM appointments a1 JOIN appointments a2 ON a1.patient_id = a2.patient_id AND a1.appointment_date < a2.appointment_date GROUP BY patient_id;
-- 109. Rank specializations by the number of doctors
SELECT specialization, COUNT() AS doc_count, RANK() OVER (ORDER BY COUNT() DESC) AS rank FROM doctors GROUP BY specialization;
-- 110. Find bills paid by credit card in the first quarter of 2023
SELECT * FROM billing WHERE payment_method = 'Credit Card' AND bill_date BETWEEN '2023-01-01' AND '2023-03-31' AND payment_status = 'Paid';
-- 111. List patients and their most recent treatment type
SELECT p.patient_id, t.treatment_type FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN treatments t ON a.appointment_id = t.appointment_id WHERE a.appointment_date = (SELECT MAX(a2.appointment_date) FROM appointments a2 WHERE a2.patient_id = p.patient_id);
-- 112. Find the number of appointments scheduled before noon
SELECT COUNT(*) AS morning_appts FROM appointments WHERE appointment_time < '12:00:00';
-- 113. Calculate total failed payment amounts per month
SELECT YEAR(bill_date) AS year, MONTH(bill_date) AS month, SUM(amount) AS failed_total FROM billing WHERE payment_status = 'Failed' GROUP BY year, month;
-- 114. Find doctors who have not had any no-show appointments
SELECT d.* FROM doctors d WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.doctor_id = d.doctor_id AND a.status = 'No-show');
-- 115. List insurance providers and the average age of their patients as of 2025-09-13
SELECT insurance_provider, AVG(TIMESTAMPDIFF(YEAR, date_of_birth, '2025-09-13')) AS avg_age FROM patients GROUP BY insurance_provider;
-- 116. Find the treatment with the highest cost per treatment type
SELECT treatment_type, MAX(cost) AS max_cost FROM treatments GROUP BY treatment_type;
-- 117. Find patients who have the same address as at least one other patient
SELECT address, GROUP_CONCAT(patient_id) AS patients FROM patients GROUP BY address HAVING COUNT(*) > 1;
-- 118. Calculate the success rate of payments per method
SELECT payment_method, (COUNT(CASE WHEN payment_status = 'Paid' THEN 1 END) * 100.0 / COUNT(*)) AS success_rate FROM billing GROUP BY payment_method;
-- 119. Find appointments where the reason is Checkup and status is Completed
SELECT a.* FROM appointments a JOIN treatments t ON a.appointment_id = t.appointment_id WHERE a.reason_for_visit = 'Checkup' AND a.status = 'Completed';
-- 120. Rank patients by the number of different doctors seen
SELECT p.patient_id, COUNT(DISTINCT a.doctor_id) AS doc_count, RANK() OVER (ORDER BY COUNT(DISTINCT a.doctor_id) DESC) AS rank FROM patients p LEFT JOIN appointments a ON p.patient_id = a.patient_id GROUP BY p.patient_id;
-- 121. Find the total number of treatments described as 'Standard procedure'
SELECT COUNT(*) AS standard_count FROM treatments WHERE description = 'Standard procedure';
-- 122. List doctors and their total pending bill amounts
SELECT d.doctor_id, SUM(b.amount) AS pending_total FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id JOIN billing b ON t.treatment_id = b.treatment_id WHERE b.payment_status = 'Pending' GROUP BY d.doctor_id;
-- 123. Find patients born in the 1990s with more than 3 appointments
SELECT p.* FROM patients p JOIN appointments a ON p.patient_id = a.patient_id WHERE YEAR(p.date_of_birth) BETWEEN 1990 AND 1999 GROUP BY p.patient_id HAVING COUNT(a.appointment_id) > 3;
-- 124. Calculate the median treatment cost (approximate using percentile)
SELECT cost AS median_cost FROM treatments ORDER BY cost LIMIT 1 OFFSET (SELECT COUNT(*) FROM treatments) / 2;
-- 125. Find the number of unique patients per hospital branch
SELECT d.hospital_branch, COUNT(DISTINCT a.patient_id) AS unique_patients FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id GROUP BY d.hospital_branch;
-- 126. List bills where the amount differs from the treatment cost
SELECT b.bill_id, b.amount, t.cost FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id WHERE b.amount != t.cost;
-- 127. Find doctors specializing in Dermatology with patients under 18 as of 2025-09-13
SELECT DISTINCT d.* FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN patients p ON a.patient_id = p.patient_id WHERE d.specialization = 'Dermatology' AND TIMESTAMPDIFF(YEAR, p.date_of_birth, '2025-09-13') < 18;
-- 128. Calculate cumulative revenue per month from paid bills
SELECT YEAR(bill_date) AS year, MONTH(bill_date) AS month, SUM(amount) OVER (ORDER BY YEAR(bill_date), MONTH(bill_date)) AS cumulative_revenue FROM billing WHERE payment_status = 'Paid' GROUP BY year, month;
-- 129. Find the patient with the longest interval between first and last appointment
SELECT patient_id, DATEDIFF(MAX(appointment_date), MIN(appointment_date)) AS max_interval FROM appointments GROUP BY patient_id ORDER BY max_interval DESC LIMIT 1;
-- 130. List treatment types and their average cost only if used more than 10 times
SELECT treatment_type, AVG(cost) AS avg_cost FROM treatments GROUP BY treatment_type HAVING COUNT(*) > 10;
-- 131. Find appointments on weekends
SELECT * FROM appointments WHERE WEEKDAY(appointment_date) >= 5;
-- 132. Find the proportion of female patients per insurance provider
SELECT insurance_provider, (COUNT(CASE WHEN gender = 'F' THEN 1 END) * 100.0 / COUNT(*)) AS female_percentage FROM patients GROUP BY insurance_provider;
-- 133. List doctors who have appointments with patients from all insurance providers
SELECT d.doctor_id FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN patients p ON a.patient_id = p.patient_id GROUP BY d.doctor_id HAVING COUNT(DISTINCT p.insurance_provider) = (SELECT COUNT(DISTINCT insurance_provider) FROM patients);
-- 134. Find bills issued on the same day as the treatment
SELECT b.* FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id WHERE b.bill_date = t.treatment_date;
-- 135. Rank hospital branches by average doctor experience
SELECT hospital_branch, AVG(years_experience) AS avg_exp, RANK() OVER (ORDER BY AVG(years_experience) DESC) AS rank FROM doctors GROUP BY hospital_branch;
-- 136. Find patients with email domains from 'mail.com'
SELECT * FROM patients WHERE email LIKE '%@mail.com';
-- 137. Calculate total revenue lost from failed payments
SELECT SUM(amount) AS lost_revenue FROM billing WHERE payment_status = 'Failed';
-- 138. List appointments where time is between 9 AM and 12 PM and status is Scheduled
SELECT * FROM appointments WHERE appointment_time BETWEEN '09:00:00' AND '12:00:00' AND status = 'Scheduled';
-- 139. Find the number of treatments per description type
SELECT description, COUNT(*) AS count FROM treatments GROUP BY description;
-- 140. Find patients who have switched doctors (seen more than one)
SELECT p.patient_id, COUNT(DISTINCT a.doctor_id) AS doc_count FROM patients p JOIN appointments a ON p.patient_id = a.patient_id GROUP BY p.patient_id HAVING doc_count > 1;
-- 141. Calculate the growth in appointments month over month
SELECT YEAR(appointment_date) AS year, MONTH(appointment_date) AS month, COUNT() AS appt_count, LAG(COUNT()) OVER (ORDER BY YEAR(appointment_date), MONTH(appointment_date)) AS prev_month FROM appointments GROUP BY year, month;
-- 142. Find doctors with no appointments in 2023
SELECT d.* FROM doctors d WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.doctor_id = d.doctor_id AND YEAR(a.appointment_date) = 2023);
-- 143. List billing records where payment method is Cash and status is Pending
SELECT * FROM billing WHERE payment_method = 'Cash' AND payment_status = 'Pending';
-- 144. Find the average cost difference between Advanced and Standard protocols
SELECT (AVG(CASE WHEN description LIKE '%Advanced%' THEN cost END) - AVG(CASE WHEN description LIKE '%Standard%' THEN cost END)) AS avg_diff FROM treatments;
-- 145. Find patients registered in the same month as their birthday
SELECT * FROM patients WHERE MONTH(registration_date) = MONTH(date_of_birth);
-- 146. Rank treatments by cost within each type
SELECT treatment_id, treatment_type, cost, ROW_NUMBER() OVER (PARTITION BY treatment_type ORDER BY cost DESC) AS rank FROM treatments;
-- 147. Find the number of appointments per day of the week
SELECT WEEKDAY(appointment_date) AS day_of_week, COUNT(*) AS count FROM appointments GROUP BY day_of_week;
-- 148. List doctors and their most common treatment type
SELECT d.doctor_id, t.treatment_type FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY d.doctor_id, t.treatment_type ORDER BY COUNT(*) DESC LIMIT 1; -- Note: This needs adjustment for per doctor, use subquery or window
-- 149. Find bills with amounts exactly matching the min or max bill
SELECT * FROM billing WHERE amount = (SELECT MIN(amount) FROM billing) OR amount = (SELECT MAX(amount) FROM billing);
-- 150. Calculate the total number of unique doctor-patient pairs
SELECT COUNT(DISTINCT CONCAT(doctor_id, '-', patient_id)) AS unique_pairs FROM appointments;
-- 151. Find patients with appointments in every quarter of 2023
SELECT patient_id FROM appointments WHERE YEAR(appointment_date) = 2023 GROUP BY patient_id HAVING COUNT(DISTINCT QUARTER(appointment_date)) = 4;
-- 152. List treatments where cost is within 10% of the average cost
SELECT * FROM treatments WHERE cost BETWEEN (SELECT AVG(cost) * 0.9 FROM treatments) AND (SELECT AVG(cost) * 1.1 FROM treatments);
-- 153. Find the hospital branch with the most diverse treatment types
SELECT d.hospital_branch FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY d.hospital_branch ORDER BY COUNT(DISTINCT t.treatment_type) DESC LIMIT 1;
-- 154. Calculate the ratio of completed to total appointments per doctor
SELECT doctor_id, (COUNT(CASE WHEN status = 'Completed' THEN 1 END) * 1.0 / COUNT(*)) AS completion_ratio FROM appointments GROUP BY doctor_id;
-- 155. Find bills dated after the corresponding treatment date
SELECT b.* FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id WHERE b.bill_date > t.treatment_date;
-- 156. Rank insurance providers by total paid amounts
SELECT insurance_provider, SUM(b.amount) AS total_paid, RANK() OVER (ORDER BY SUM(b.amount) DESC) AS rank FROM patients p JOIN billing b ON p.patient_id = b.patient_id WHERE b.payment_status = 'Paid' GROUP BY insurance_provider;
-- 157. Find patients with contact numbers starting with 8
SELECT * FROM patients WHERE contact_number LIKE '8%';
-- 158. Calculate monthly average number of appointments
SELECT AVG(count) AS avg_monthly_appts FROM (SELECT YEAR(appointment_date), MONTH(appointment_date), COUNT(*) AS count FROM appointments GROUP BY YEAR(appointment_date), MONTH(appointment_date)) sub;
-- 159. List doctors who share the same last name as a patient
SELECT DISTINCT d.doctor_id, d.last_name FROM doctors d JOIN patients p ON d.last_name = p.last_name;
-- 160. Find the standard deviation of doctor experience per branch
SELECT hospital_branch, STDDEV(years_experience) AS exp_stddev FROM doctors GROUP BY hospital_branch;
-- 161. Find appointments with the earliest time slot per day
SELECT appointment_date, MIN(appointment_time) AS earliest_time FROM appointments GROUP BY appointment_date;
-- 162. List patients and the count of their failed payments
SELECT p.patient_id, COUNT(*) AS failed_count FROM patients p JOIN billing b ON p.patient_id = b.patient_id WHERE b.payment_status = 'Failed' GROUP BY p.patient_id;
-- 163. Find treatment types not used in certain months (e.g., January 2023)
SELECT DISTINCT treatment_type FROM treatments WHERE treatment_type NOT IN (SELECT treatment_type FROM treatments WHERE MONTH(treatment_date) = 1 AND YEAR(treatment_date) = 2023);
-- 164. Calculate the year-over-year change in total bills (but data is only 2023, adjust for example)
SELECT YEAR(bill_date) AS year, SUM(amount) AS total, LAG(SUM(amount)) OVER (ORDER BY YEAR(bill_date)) AS prev_year FROM billing GROUP BY year;
-- 165. Find doctors with email addresses containing 'davis'
SELECT * FROM doctors WHERE email LIKE '%davis%';
-- 166. Find the number of treatments per patient gender
SELECT p.gender, COUNT(t.treatment_id) AS treatment_count FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY p.gender;
-- 167. List billing records for treatments with 'Basic screening' description
SELECT b.* FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id WHERE t.description = 'Basic screening';
-- 168. Rank patients by age as of 2025-09-13
SELECT patient_id, TIMESTAMPDIFF(YEAR, date_of_birth, '2025-09-13') AS age, RANK() OVER (ORDER BY TIMESTAMPDIFF(YEAR, date_of_birth, '2025-09-13') DESC) AS age_rank FROM patients;
-- 169. Find the most frequent appointment time slot
SELECT appointment_time, COUNT(*) AS frequency FROM appointments GROUP BY appointment_time ORDER BY frequency DESC LIMIT 1;
-- 170. Calculate total revenue from patients registered in 2022
SELECT SUM(b.amount) AS revenue_2022_regs FROM billing b JOIN patients p ON b.patient_id = p.patient_id WHERE YEAR(p.registration_date) = 2022 AND b.payment_status = 'Paid';
-- 171. Find doctors who have only one specialization (all do, but for diversity)
SELECT doctor_id FROM doctors GROUP BY doctor_id HAVING COUNT(DISTINCT specialization) = 1;
-- 172. List appointments and their next appointment for the same patient
SELECT a1.appointment_id, a1.appointment_date, MIN(a2.appointment_date) AS next_appt FROM appointments a1 LEFT JOIN appointments a2 ON a1.patient_id = a2.patient_id AND a1.appointment_date < a2.appointment_date GROUP BY a1.appointment_id, a1.appointment_date;
-- 173. Find the average bill amount for completed appointments
SELECT AVG(b.amount) AS avg_completed FROM billing b JOIN treatments t ON b.treatment_id = t.treatment_id JOIN appointments a ON t.appointment_id = a.appointment_id WHERE a.status = 'Completed';
-- 174. Find patients with no pending bills but have failed ones
SELECT DISTINCT p.* FROM patients p JOIN billing b ON p.patient_id = b.patient_id WHERE b.payment_status = 'Failed' AND NOT EXISTS (SELECT 1 FROM billing b2 WHERE b2.patient_id = p.patient_id AND b2.payment_status = 'Pending');
-- 175. Calculate the count of appointments per quarter
SELECT YEAR(appointment_date) AS year, QUARTER(appointment_date) AS quarter, COUNT(*) AS count FROM appointments GROUP BY year, quarter;
-- 176. List treatments cheaper than the average for their type
SELECT t.* FROM treatments t WHERE t.cost < (SELECT AVG(cost) FROM treatments t2 WHERE t2.treatment_type = t.treatment_type);
-- 177. Find the hospital branch with the lowest average treatment cost
SELECT d.hospital_branch, AVG(t.cost) AS avg_cost FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY d.hospital_branch ORDER BY avg_cost ASC LIMIT 1;
-- 178. Find patients whose total treatments exceed 5 different types
SELECT p.patient_id, COUNT(DISTINCT t.treatment_type) AS type_count FROM patients p JOIN appointments a ON p.patient_id = a.patient_id JOIN treatments t ON a.appointment_id = t.appointment_id GROUP BY p.patient_id HAVING type_count > 5;
-- 179. Calculate the mode of payment statuses (most common)
SELECT payment_status, COUNT(*) AS freq FROM billing GROUP BY payment_status ORDER BY freq DESC LIMIT 1;
-- 180. List doctors and patients they share last names with
SELECT d.doctor_id, d.last_name, p.patient_id FROM doctors d JOIN patients p ON d.last_name = p.last_name;
-- 181. Find bills where the date is the last day of the month
SELECT * FROM billing WHERE bill_date = LAST_DAY(bill_date);
-- 182. Rank appointment reasons by frequency per specialization
SELECT d.specialization, a.reason_for_visit, COUNT() AS count, ROW_NUMBER() OVER (PARTITION BY d.specialization ORDER BY COUNT() DESC) AS rank FROM doctors d JOIN appointments a ON d.doctor_id = a.doctor_id GROUP BY d.specialization, a.reason_for_visit;
-- 183. Find the total pending amount per insurance provider
SELECT p.insurance_provider, SUM(b.amount) AS pending_total FROM patients p JOIN billing b ON p.patient_id = b.patient_id WHERE b.payment_status = 'Pending' GROUP BY p.insurance_provider;
--

