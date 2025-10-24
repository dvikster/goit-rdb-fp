-- 1. Завантаження данних
CREATE SCHEMA IF NOT EXISTS pandemic;

USE pandemic;
SELECT * FROM infectious_cases;

-- 2.1 Нормалізуйте таблицю infectious_cases до 3ї нормальної форми. Збережіть у цій же схемі дві таблиці з нормалізованими даними.
SELECT COUNT(*) FROM infectious_cases;

-- 2.2 
CREATE TABLE countries (
id_country INT PRIMARY KEY AUTO_INCREMENT,
entity VARCHAR(255) NOT NULL,
code VARCHAR(10) UNIQUE NOT NULL
);

INSERT IGNORE INTO countries (entity, code)
SELECT DISTINCT Entity, Code FROM infectious_cases;

SELECT * FROM pandemic.countries;

-- 2.3
CREATE TABLE normalized_infectious_cases (
    id INT PRIMARY KEY AUTO_INCREMENT,
    country_id INT,
    year INT,
    number_yaws TEXT,
    polio_cases INT,
    cases_guinea_worm INT,
    number_rabies TEXT,
    number_malaria TEXT,
    number_hiv TEXT,
    number_tuberculosis TEXT,
    number_smallpox TEXT,
    number_cholera_cases TEXT,
    FOREIGN KEY (country_id) REFERENCES countries(id_country)
);

-- 2.4
INSERT INTO normalized_infectious_cases (
    country_id,
    year,
    number_yaws,
    polio_cases,
    cases_guinea_worm,
    number_rabies,
    number_malaria,
    number_hiv,
    number_tuberculosis,
    number_smallpox,
    number_cholera_cases
)
SELECT 
    c.id_country,
    i.Year,
    i.Number_yaws,
    i.polio_cases,
    i.cases_guinea_worm,
    i.Number_rabies,
    i.Number_malaria,
    i.Number_hiv,
    i.Number_tuberculosis,
    i.Number_smallpox,
    i.Number_cholera_cases
FROM infectious_cases AS i
JOIN countries AS c 
    ON i.Code = c.code;
    
-- 3. Аналіз даних: середнє, мінімальне, максимальне та сумарне значення Number_rabies
SELECT 
    Entity,
    Code,
    AVG(CAST(Number_rabies AS SIGNED)) AS avg_rabies,
    MIN(CAST(Number_rabies AS SIGNED)) AS min_rabies,
    MAX(CAST(Number_rabies AS SIGNED)) AS max_rabies,
    SUM(CAST(Number_rabies AS SIGNED)) AS sum_rabies
FROM infectious_cases
WHERE Number_rabies <> ''
GROUP BY Entity, Code
ORDER BY avg_rabies DESC
LIMIT 10;
    
-- 4. Побудова колонки різниці в роках
SELECT 
    year,
    STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS first_january_date,
	CURRENT_DATE() AS current_dates,
	TIMESTAMPDIFF(YEAR, STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d'), CURRENT_DATE()) AS year_difference
FROM normalized_infectious_cases;

-- 5.1 Створення функції
DELIMITER //
CREATE FUNCTION calculate_year_difference(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
	DECLARE first_january_date DATE;
	DECLARE current_dates DATE;
	DECLARE difference INT;
	SET first_january_date = STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d');
	SET current_dates = CURDATE();
	SET difference = TIMESTAMPDIFF(YEAR, first_january_date, current_dates);
	RETURN difference;
END//
DELIMITER ;

-- 5.2 Використання функції
SELECT 
    Year, 
    calculate_year_difference(Year) AS year_difference_from_function
FROM infectious_cases;