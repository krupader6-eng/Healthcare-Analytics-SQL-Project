CREATE DATABASE healthcare_analytics;

USE healthcare_analytics;

USE healthcare_analytics;

SHOW TABLES;

SELECT COUNT(*) FROM patients;

SELECT COUNT(*) FROM doctors;

SELECT COUNT(*) FROM departments;

SELECT COUNT(*) FROM appointments;

SELECT COUNT(*) FROM admissions;

SELECT COUNT(*) FROM billing;   


SELECT *
FROM patients
LIMIT 10;   


SELECT COUNT(patient_id) AS total_patients
FROM patients;   

SELECT 
    gender,
    COUNT(*) AS total_patients
FROM patients
GROUP BY gender;    

SELECT 
    city,
    COUNT(*) AS total_patients
FROM patients 
GROUP BY city
ORDER BY total_patients DESC;   

SELECT 
    patient_id,
    patient_name,
    registration_date
FROM patients
ORDER BY registration_date DESC
LIMIT 10;   

SELECT 
    YEAR(registration_date) AS registration_year,
    COUNT(*) AS total_patients
FROM patients
GROUP BY YEAR(registration_date)
ORDER BY total_patients DESC;     

SELECT COUNT(*) AS total_doctors
FROM doctors;

SELECT 
    doctor_name,
    experience_years
FROM doctors
ORDER BY experience_years DESC
LIMIT 5;  


SELECT 
    doctor_name,
    consultation_fee
FROM doctors
ORDER BY consultation_fee DESC
LIMIT 5;    

SELECT COUNT(*) AS total_departments
FROM departments;


SELECT 
    d.department_name,
    COUNT(doc.doctor_id) AS total_doctors
FROM departments d
LEFT JOIN doctors doc
    ON d.department_id = doc.department_id
GROUP BY d.department_name
ORDER BY total_doctors DESC;   

SELECT 
    d.department_name,
    COUNT(doc.doctor_id) AS total_doctors
FROM departments d
LEFT JOIN doctors doc
    ON d.department_id = doc.department_id
GROUP BY d.department_name
ORDER BY total_doctors DESC
LIMIT 1;  

SELECT COUNT(*) AS total_appointments
FROM appointments;  

SELECT
    appointment_status,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY appointment_status;

SELECT
    booking_channel,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY booking_channel
ORDER BY total_appointments DESC;

SELECT
    d.doctor_name,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a
    ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_name
ORDER BY total_appointments DESC
LIMIT 5;    


SELECT
    dep.department_name,
    COUNT(a.appointment_id) AS total_appointments
FROM departments dep
JOIN appointments a
    ON dep.department_id = a.department_id
GROUP BY dep.department_name
ORDER BY total_appointments DESC; 


SELECT
    ROUND(
        SUM(CASE
            WHEN appointment_status = 'Completed'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM appointments;   

SELECT COUNT(*) AS total_admissions
FROM admissions;   

SELECT
    discharge_status,
    COUNT(*) AS total_patients
FROM admissions
GROUP BY discharge_status;   

SELECT
    ROUND(AVG(length_of_stay_days), 2) AS avg_stay_days
FROM admissions;   

SELECT
    d.department_name,
    COUNT(a.admission_id) AS total_admissions
FROM admissions a
JOIN departments d
    ON a.department_id = d.department_id
GROUP BY d.department_name
ORDER BY total_admissions DESC;  

SELECT
    p.patient_name,
    a.admission_date,
    a.discharge_date,
    a.length_of_stay_days
FROM admissions a
JOIN patients p
    ON a.patient_id = p.patient_id
ORDER BY a.length_of_stay_days DESC
LIMIT 10;  

SELECT
    DATE_FORMAT(admission_date, '%Y-%m') AS admission_month,
    COUNT(*) AS total_admissions
FROM admissions
GROUP BY admission_month
ORDER BY admission_month;  

SELECT
    SUM(total_amount) AS total_revenue
FROM billing; 

SELECT
    payment_status,
    COUNT(*) AS total_bills
FROM billing
GROUP BY payment_status;  

SELECT
    payment_status,
    SUM(total_amount) AS total_amount
FROM billing
GROUP BY payment_status;  

SELECT
    DATE_FORMAT(bill_date, '%Y-%m') AS bill_month,
    SUM(total_amount) AS monthly_revenue
FROM billing
GROUP BY bill_month
ORDER BY bill_month;  

SELECT
    p.patient_name,
    SUM(b.total_amount) AS total_spending
FROM patients p
JOIN billing b
    ON p.patient_id = b.patient_id
GROUP BY p.patient_id, p.patient_name
ORDER BY total_spending DESC
LIMIT 10;  

SELECT
    d.department_name,
    SUM(b.total_amount) AS total_revenue
FROM billing b
JOIN admissions a
    ON b.admission_id = a.admission_id
JOIN departments d
    ON a.department_id = d.department_id
GROUP BY d.department_name
ORDER BY total_revenue DESC;   

SELECT
    ROUND(AVG(total_amount), 2) AS average_bill
FROM billing;  

SELECT
    SUM(total_amount) AS pending_amount
FROM billing
WHERE payment_status = 'Pending';

SELECT
    ROUND(
        SUM(CASE
            WHEN payment_status = 'Paid'
            THEN total_amount ELSE 0
        END) * 100.0 / SUM(total_amount), 2
    ) AS collection_rate
FROM billing;

SELECT
    patient_id,
    total_amount
FROM billing
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM billing
)
ORDER BY total_amount DESC;

SELECT
    doctor_name
FROM doctors
WHERE doctor_id = (
    SELECT doctor_id
    FROM appointments
    GROUP BY doctor_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

WITH department_revenue AS (
    SELECT
        d.department_name,
        SUM(b.total_amount) AS total_revenue
    FROM billing b
    JOIN admissions a
        ON b.admission_id = a.admission_id
    JOIN departments d
        ON a.department_id = d.department_id
    GROUP BY d.department_name
)
SELECT *
FROM department_revenue
WHERE total_revenue > 500000
ORDER BY total_revenue DESC;  

SELECT
    d.doctor_name,
    dep.department_name,
    COUNT(a.appointment_id) AS total_appointments,

    RANK() OVER (
        PARTITION BY dep.department_name
        ORDER BY COUNT(a.appointment_id) DESC
    ) AS doctor_rank

FROM doctors d
JOIN departments dep
    ON d.department_id = dep.department_id
JOIN appointments a
    ON d.doctor_id = a.doctor_id

GROUP BY
    d.doctor_id,
    d.doctor_name,
    dep.department_name;  
    
    
    WITH doctor_appointments AS (
    SELECT
        d.doctor_id,
        d.doctor_name,
        dep.department_name,
        COUNT(a.appointment_id) AS total_appointments
    FROM doctors d
    JOIN departments dep
        ON d.department_id = dep.department_id
    JOIN appointments a
        ON d.doctor_id = a.doctor_id
    GROUP BY
        d.doctor_id,
        d.doctor_name,
        dep.department_name
),
doctor_ranking AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY department_name
            ORDER BY total_appointments DESC
        ) AS ranking
    FROM doctor_appointments
)
SELECT *
FROM doctor_ranking
WHERE ranking <= 5;

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(bill_date, '%Y-%m') AS month,
        SUM(total_amount) AS revenue
    FROM billing
    GROUP BY DATE_FORMAT(bill_date, '%Y-%m')
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (
        ORDER BY month
    ) AS previous_month_revenue,
    revenue - LAG(revenue) OVER (
        ORDER BY month
    ) AS revenue_difference
FROM monthly_sales
ORDER BY month;

SELECT *
FROM patients
WHERE patient_id IS NULL
   OR patient_name IS NULL
   OR gender IS NULL
   OR city IS NULL
   OR registration_date IS NULL;

SELECT
    patient_id,
    COUNT(*) AS duplicate_count
FROM patients
GROUP BY patient_id
HAVING COUNT(*) > 1;

SELECT *
FROM appointments
WHERE appointment_status NOT IN (
    'Completed',
    'Cancelled',
    'No Show'
);

SELECT *
FROM billing
WHERE total_amount < 0;

SELECT *
FROM admissions
WHERE discharge_date < admission_date
   OR length_of_stay_days < 0;

SELECT a.*
FROM appointments a
LEFT JOIN patients p
ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

SELECT a.*
FROM appointments a
LEFT JOIN doctors d
ON a.doctor_id = d.doctor_id
WHERE d.doctor_id IS NULL;

SELECT ad.*
FROM admissions ad
LEFT JOIN patients p
ON ad.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

SELECT a.*
FROM appointments a
LEFT JOIN patients p
ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;


SELECT b.*
FROM billing b
LEFT JOIN patients p
ON b.patient_id = p.patient_id
WHERE p.patient_id IS NULL; 

SELECT ad.*
FROM admissions ad
LEFT JOIN departments d
ON ad.department_id = d.department_id
WHERE d.department_id IS NULL;  

SELECT a.*
FROM appointments a
LEFT JOIN doctors d
ON a.doctor_id = d.doctor_id
WHERE d.doctor_id IS NULL;  


SELECT b.*
FROM billing b
LEFT JOIN admissions ad
ON b.admission_id = ad.admission_id
WHERE ad.admission_id IS NULL;  

SELECT ad.*
FROM admissions ad
LEFT JOIN doctors d
ON ad.doctor_id = d.doctor_id
WHERE d.doctor_id IS NULL;  

DESCRIBE billing;  

SELECT b.*
FROM billing b
LEFT JOIN appointments a
ON b.appointment_id = a.appointment_id
WHERE a.appointment_id IS NULL;   

DESCRIBE admissions;  

SELECT b.*
FROM billing b
LEFT JOIN admissions ad
ON CAST(b.admission_id AS UNSIGNED) = ad.admission_id
WHERE ad.admission_id IS NULL;  

SELECT d.*
FROM doctors d
LEFT JOIN departments dep
ON d.department_id = dep.department_id
WHERE dep.department_id IS NULL;   

DESCRIBE appointments;  

SELECT a.*
FROM appointments a
LEFT JOIN departments d
ON a.department_id = d.department_id
WHERE d.department_id IS NULL;   

SELECT patient_id, COUNT(*) AS duplicate_count
FROM patients
GROUP BY patient_id
HAVING COUNT(*) > 1;   

SELECT appointment_id, COUNT(*) AS duplicate_count
FROM appointments
GROUP BY appointment_id
HAVING COUNT(*) > 1;  

SELECT admission_id, COUNT(*) AS duplicate_count
FROM admissions
GROUP BY admission_id
HAVING COUNT(*) > 1;  

SELECT department_id, COUNT(*) AS duplicate_count
FROM departments
GROUP BY department_id
HAVING COUNT(*) > 1;   

SELECT bill_id, COUNT(*) AS duplicate_count
FROM billing
GROUP BY bill_id
HAVING COUNT(*) > 1;

DESCRIBE billing;  

SELECT *
FROM billing
WHERE bill_id IS NULL
   OR patient_id IS NULL
   OR total_amount IS NULL
   OR payment_status IS NULL;

SELECT *
FROM doctors
WHERE doctor_id IS NULL
   OR doctor_name IS NULL
   OR department_id IS NULL
   OR experience_years IS NULL
   OR consultation_fee IS NULL;  
   
   SELECT *
FROM departments
WHERE department_id IS NULL
   OR department_name IS NULL;  
   
   SELECT *
FROM appointments
WHERE appointment_id IS NULL
   OR patient_id IS NULL
   OR doctor_id IS NULL
   OR department_id IS NULL
   OR appointment_date IS NULL
   OR appointment_status IS NULL;  
   
   
   SELECT *
FROM admissions
WHERE admission_id IS NULL
   OR patient_id IS NULL
   OR department_id IS NULL
   OR admission_date IS NULL
   OR discharge_date IS NULL
   OR length_of_stay_days IS NULL;  
   
   
SELECT
    patient_id,
    COUNT(*) AS total_bills,
    SUM(total_amount) AS total_spending
FROM billing
GROUP BY patient_id
ORDER BY total_bills DESC
LIMIT 10;  


SELECT
    d.department_name,
    COUNT(DISTINCT a.admission_id) AS total_admissions,
    SUM(b.total_amount) AS total_revenue
FROM departments d
LEFT JOIN admissions a
    ON d.department_id = a.department_id
LEFT JOIN billing b
    ON a.admission_id = CAST(b.admission_id AS UNSIGNED)
GROUP BY d.department_name
ORDER BY total_revenue DESC;   


SELECT
    d.department_name,
    COUNT(DISTINCT a.admission_id) AS total_admissions,
    COALESCE(SUM(b.total_amount), 0) AS total_revenue
FROM departments d
LEFT JOIN admissions a
    ON d.department_id = a.department_id
LEFT JOIN billing b
    ON a.admission_id = CAST(b.admission_id AS UNSIGNED)
GROUP BY d.department_name
ORDER BY total_revenue DESC;    

SELECT
    d.department_name,
    ROUND(AVG(a.length_of_stay_days), 2) AS avg_stay_days
FROM departments d
JOIN admissions a
    ON d.department_id = a.department_id
GROUP BY d.department_name
ORDER BY avg_stay_days DESC;

SELECT
    p.patient_id,
    p.patient_name,
    SUM(b.total_amount) AS total_spending
FROM patients p
JOIN billing b
    ON p.patient_id = b.patient_id
GROUP BY p.patient_id, p.patient_name
ORDER BY total_spending DESC
LIMIT 10;

SELECT
    p.patient_id,
    p.patient_name,
    COUNT(a.admission_id) AS total_admissions
FROM patients p
JOIN admissions a
    ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.patient_name
HAVING COUNT(a.admission_id) > 1
ORDER BY total_admissions DESC;

SELECT
    p.patient_id,
    p.patient_name,
    COUNT(DISTINCT ap.appointment_id) AS total_appointments,
    COUNT(DISTINCT ad.admission_id) AS total_admissions
FROM patients p
LEFT JOIN appointments ap
    ON p.patient_id = ap.patient_id
LEFT JOIN admissions ad
    ON p.patient_id = ad.patient_id
GROUP BY p.patient_id, p.patient_name
ORDER BY total_appointments DESC;

SELECT
    d.doctor_name,
    SUM(b.total_amount) AS total_revenue
FROM doctors d
JOIN admissions a
    ON d.doctor_id = a.doctor_id
JOIN billing b
    ON a.admission_id = CAST(b.admission_id AS UNSIGNED)
GROUP BY d.doctor_id, d.doctor_name
ORDER BY total_revenue DESC;

SELECT
    d.doctor_name,
    COUNT(a.appointment_id) AS completed_appointments
FROM doctors d
JOIN appointments a
    ON d.doctor_id = a.doctor_id
WHERE a.appointment_status = 'Completed'
GROUP BY d.doctor_id, d.doctor_name
ORDER BY completed_appointments DESC;

SELECT
    payment_status,
    COUNT(*) AS total_bills,
    SUM(total_amount) AS total_amount
FROM billing
GROUP BY payment_status;


WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(bill_date, '%Y-%m') AS bill_month,
        SUM(total_amount) AS revenue
    FROM billing
    GROUP BY DATE_FORMAT(bill_date, '%Y-%m')
)
SELECT
    bill_month,
    revenue,
    LAG(revenue) OVER (ORDER BY bill_month) AS previous_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY bill_month))
        * 100.0 /
        NULLIF(LAG(revenue) OVER (ORDER BY bill_month), 0),
        2
    ) AS growth_percentage
FROM monthly_revenue
ORDER BY bill_month;   

SELECT
    bill_id,
    patient_id,
    total_amount,
    payment_status
FROM billing
ORDER BY total_amount DESC
LIMIT 10;   



SELECT
    appointment_status,
    COUNT(*) AS total_appointments,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM appointments),
        2
    ) AS percentage
FROM appointments
GROUP BY appointment_status ;    




SELECT
    d.doctor_name,
    COUNT(a.appointment_id) AS total_appointments,
    DENSE_RANK() OVER (
        ORDER BY COUNT(a.appointment_id) DESC
    ) AS doctor_rank
FROM doctors d
LEFT JOIN appointments a
    ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.doctor_name;   


SELECT
    ROUND(
        SUM(total_amount) /
        NULLIF(COUNT(DISTINCT patient_id), 0),
        2
    ) AS avg_revenue_per_patient
FROM billing;   

SELECT
    discharge_status,
    COUNT(*) AS total_admissions,
    ROUND(AVG(length_of_stay_days), 2) AS avg_stay_days
FROM admissions
GROUP BY discharge_status
ORDER BY total_admissions DESC;   




SELECT
    (SELECT COUNT(*) FROM patients) AS total_patients,

    (SELECT COUNT(*) FROM doctors) AS total_doctors,

    (SELECT COUNT(*) FROM departments) AS total_departments,

    (SELECT COUNT(*) FROM appointments) AS total_appointments,

    (SELECT COUNT(*) FROM admissions) AS total_admissions,

    (SELECT ROUND(SUM(total_amount), 2)
     FROM billing) AS total_revenue,

    (SELECT ROUND(AVG(total_amount), 2)
     FROM billing) AS average_bill,

    (SELECT COUNT(*)
     FROM appointments
     WHERE appointment_status = 'Completed')
     AS completed_appointments;