CREATE DATABASE BANK_LOAN_ANALYSIS;
USE BANK_LOAN_ANALYSIS;

CREATE TABLE LOAN_DATA (
    id BIGINT PRIMARY KEY,
    member_id BIGINT,
    loan_amnt DECIMAL(15,2),
    funded_amnt_inv DECIMAL(15,2),
    term VARCHAR(30),
    int_rate DECIMAL(7,4),
    installment DECIMAL(12,2),
    grade VARCHAR(5),
    home_ownership VARCHAR(30),
    annual_inc DECIMAL(15,2),
    verification_status VARCHAR(50),
    issue_d DATE,
    loan_status VARCHAR(50),
    purpose VARCHAR(100),
    title VARCHAR(200),
    total_pymnt DECIMAL(15,2),
    total_pymnt_inv DECIMAL(15,2),
    total_rec_prncp DECIMAL(15,2),
    total_rec_int DECIMAL(15,2)
);
SELECT * FROM LOAN_DATA;
SELECT COUNT(*) AS TOTAL_RECORDS
FROM LOAN_DATA;

-- Total Loan Applications

SELECT COUNT(*) AS TOTAL_LOAN_APPLICATIONS
FROM LOAN_DATA;

-- Total Loan Amount

SELECT SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA;

-- Average Loan Amount

SELECT AVG(LOAN_AMNT) AS AVG_LOAN_AMOUNT
FROM LOAN_DATA;

-- Highest and Lowest Loan Amount

SELECT MAX(LOAN_AMNT) AS HIGHEST_LOWN_AMOUNT,
MIN(LOAN_AMNT) AS LOWEST_LOWN_AMOUNT
FROM LOAN_DATA;

-- Average Interest Rate

SELECT AVG(INT_RATE) AS AVERAGE_INTEREST_RATE
FROM LOAN_DATA;

-- Loan Applications by Loan Status

SELECT LOAN_STATUS , COUNT(*) AS TOTAL_LOAN_APPLICATIONS
FROM LOAN_DATA
GROUP BY LOAN_STATUS;

-- Fully Paid Loan Applications

SELECT LOAN_STATUS , COUNT(*) AS TOTAL_LOAN_APPLICATIONS
FROM LOAN_DATA
WHERE LOAN_STATUS LIKE "FULLY PAID"
group by LOAN_STATUS;

-- Charged-Off Loan Applications

SELECT LOAN_STATUS , COUNT(*) AS TOTAL_LOAN_APPLICATIONS
FROM LOAN_DATA
WHERE LOAN_STATUS LIKE "Charged Off"
group by LOAN_STATUS;

-- Good Loans vs Bad Loans Percentage

SELECT
    COUNT(*) AS TOTAL_LOAN_APPLICATIONS,

    SUM(CASE
        WHEN LOAN_STATUS IN ('Fully Paid', 'Current')
        THEN 1 ELSE 0
    END) AS GOOD_LOAN_APPLICATIONS,

    ROUND(
        SUM(CASE
            WHEN LOAN_STATUS IN ('Fully Paid', 'Current')
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS GOOD_LOAN_PERCENTAGE,

    SUM(CASE
        WHEN LOAN_STATUS = 'Charged Off'
        THEN 1 ELSE 0
    END) AS BAD_LOAN_APPLICATIONS,

    ROUND(
        SUM(CASE
            WHEN LOAN_STATUS = 'Charged Off'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS BAD_LOAN_PERCENTAGE

FROM LOAN_DATA;

-- Total Amount Received

SELECT SUM(TOTAL_PYMNT) AS Total_Amount_Received
FROM LOAN_DATA;

-- Total Principal Amount Received

SELECT SUM(TOTAL_REC_PRNCP) AS Total_Principal_Amount_Received
FROM LOAN_DATA;

-- Total Interest Received

SELECT SUM(TOTAL_REC_INT) AS Total_Interest_Received
FROM LOAN_DATA;

-- Loan Applications by Home Ownership

SELECT home_ownership, COUNT(*) AS TOTAL_APPLICATIONS_BY_HOME_OWNERSHIP
FROM LOAN_DATA
GROUP BY home_ownership;

-- Average Annual Income by Loan Grade

SELECT  grade , AVG(ANNUAL_INC) AS AVG_ANNUAL_INCOME_BY_LOAN_GRADE
FROM LOAN_DATA
GROUP BY GRADE;

-- Most Popular Loan Purpose

SELECT PURPOSE ,
COUNT(*) AS NO_OF_APPLICATIONS
FROM LOAN_DATA
GROUP BY PURPOSE
ORDER BY COUNT(*) DESC;

-- Calculate the average loan amount for each loan purpose.

SELECT PURPOSE, AVG(LOAN_AMNT) AS AVG_LOAN_AMNT
FROM LOAN_DATA
GROUP BY PURPOSE;

-- Find the number of loan applications for each verification status

SELECT VERIFICATION_STATUS, COUNT(*) AS NO_OF_LOAN_APPLICATIONS
FROM LOAN_DATA
GROUP BY VERIFICATION_STATUS;

-- Find the number of loan applications submitted each month

SELECT YEAR(ISSUE_D) AS YEAR , monthname(ISSUE_D) AS MONTH,
COUNT(*) AS NO_OF_APPLICATIONS
FROM LOAN_DATA
GROUP BY YEAR(ISSUE_D) , monthname(ISSUE_D);

-- Calculate the total loan amount and total amount received for each month

SELECT
    YEAR(ISSUE_D) AS YEAR,
    MONTHNAME(ISSUE_D) AS MONTH,
    SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT,
    SUM(TOTAL_PYMNT_INV) AS TOTAL_AMOUNT_RECEIVED
FROM LOAN_DATA
GROUP BY YEAR(ISSUE_D), MONTH(ISSUE_D);

-- Find the loan grade with the highest charged-off rate.

SELECT GRADE , COUNT(*) AS TOTAL_APPLICATIONS,
   ROUND(SUM(CASE WHEN LOAN_STATUS = "CHARGED OFF" THEN 1
    ELSE 0
    END) * 100 / COUNT(*),2) AS charged_off_rate
    FROM LOAN_DATA
    GROUP BY GRADE
    ORDER BY charged_off_rate DESC;
    
-- Rank loan purposes based on their total loan amount, from highest to lowest

SELECT PURPOSE,SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT,
RANK() OVER (ORDER BY SUM(LOAN_AMNT) DESC) AS PURPOSE_RANK
FROM LOAN_DATA
GROUP BY PURPOSE;

-- Top 5 Loan Grades

SELECT GRADE , 
SUM(total_pymnt) AS TOTAL_AMOUNT_RECIVED
FROM LOAN_DATA
GROUP BY GRADE
ORDER BY TOTAL_AMOUNT_RECIVED DESC
LIMIT 5;

-- Loan Grade Contribution

WITH INFO AS (
SELECT GRADE, 
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE
)
SELECT * ,
SUM(TOTAL_LOAN_AMOUNT)OVER() AS TOTAL_COMPANY_AMOUNT,
ROUND(TOTAL_LOAN_AMOUNT*100/SUM(TOTAL_LOAN_AMOUNT)OVER(),2) AS LOAN_GRADE_CONTRIBUTION
FROM INFO;

-- Loan Amount vs Amount Received

SELECT SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT,
SUM(total_pymnt) AS TOTAL_AMOUNT_RECIEVED,
SUM(LOAN_AMNT) -SUM(total_pymnt) as DIFFERENCE_BETWEEN_THEM
FROM LOAN_DATA;

-- Loan Performance by Term

SELECT TERM,
COUNT(*) AS TOTAL_LOAN_APPLICATIONS,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT,
SUM(TOTAL_PYMNT) AS TOTAL_PAYMENT,
AVG(INT_RATE) AS AVERAGE_INTEREST_RATE
FROM LOAN_DATA
GROUP BY TERM;

-- Second Highest Loan Amount

SELECT DISTINCT LOAN_AMNT
FROM LOAN_DATA
ORDER BY LOAN_AMNT DESC
LIMIT 1 OFFSET 1;

-- charged-off rate is greater than the overall charged-off rate

WITH INFO AS (
    SELECT
        GRADE,
        COUNT(*) AS TOTAL_APPLICATIONS,
        SUM(CASE
            WHEN LOAN_STATUS = 'Charged Off' THEN 1
            ELSE 0
        END) AS CHARGED_OFF_COUNT
    FROM LOAN_DATA
    GROUP BY GRADE
),
OVER_ALL AS (
    SELECT
        SUM(CASE
            WHEN LOAN_STATUS = 'Charged Off' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*) AS OVERALL_CHARGED_OFF_RATE
    FROM LOAN_DATA
)
SELECT
    GRADE,
    ROUND(CHARGED_OFF_COUNT * 100.0 / TOTAL_APPLICATIONS, 2)
        AS GRADE_CHARGED_OFF_RATE,
    ROUND(OVERALL_CHARGED_OFF_RATE, 2)
        AS OVERALL_CHARGED_OFF_RATE
FROM INFO
CROSS JOIN OVER_ALL
WHERE CHARGED_OFF_COUNT * 100.0 / TOTAL_APPLICATIONS
      > OVERALL_CHARGED_OFF_RATE;
      
-- Month-over-Month Growth

WITH INFO AS (
    SELECT
        YEAR(ISSUE_D) AS YEAR,
        MONTH(ISSUE_D) AS MONTH_NUMBER,
        MONTHNAME(ISSUE_D) AS MONTH_NAME,
        COUNT(*) AS TOTAL_APPLICATIONS
    FROM LOAN_DATA
    GROUP BY YEAR(ISSUE_D),
             MONTH(ISSUE_D),
             MONTHNAME(ISSUE_D)
),
PRE AS (
    SELECT *,
        LAG(TOTAL_APPLICATIONS) OVER (
            ORDER BY YEAR, MONTH_NUMBER
        ) AS PREVIOUS_MONTH_APPLICATIONS
    FROM INFO
)
SELECT
    YEAR,
    MONTH_NAME,
    TOTAL_APPLICATIONS,
    PREVIOUS_MONTH_APPLICATIONS,
    ROUND(
        (TOTAL_APPLICATIONS - PREVIOUS_MONTH_APPLICATIONS)
        * 100.0 / NULLIF(PREVIOUS_MONTH_APPLICATIONS, 0),
        2
    ) AS GROWTH_PERCENTAGE
FROM PRE
ORDER BY YEAR, MONTH_NUMBER;

-- Rank Loan Purposes by Amount Received

SELECT PURPOSE,
SUM(TOTAL_PYMNT) AS TOTAL_AMOUNT_RECEIVED,
RANK() OVER (ORDER BY SUM(TOTAL_PYMNT) DESC) AS PURPOSE_RANK
FROM LOAN_DATA
GROUP BY PURPOSE;

-- Highest Interest Rate by Grade

SELECT GRADE,
AVG(INT_RATE) AS AVG_INTEREST_RATE,
RANK() OVER ( ORDER BY AVG(INT_RATE) DESC) AS GRADE_RANK
FROM LOAN_DATA
GROUP BY GRADE;

-- Total Loan Amount by Grade

SELECT GRADE,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE;

-- Average Interest Rate by Purpose

SELECT PURPOSE,
AVG(INT_RATE) AS AVG_INTEREST_RATE
FROM LOAN_DATA;
GROUP BY PURPOSE;

-- Find loan grades that have more than 100 loan applications.

SELECT GRADE , COUNT(*) AS NO_OF_APPLICATIONS
FROM LOAN_DATA
GROUP BY GRADE
HAVING COUNT(*) > 100;

-- Find loan purposes where the average loan amount is greater than 10,000

SELECT PURPOSE,
AVG(LOAN_AMNT) AS AVG_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY PURPOSE
HAVING AVG(LOAN_AMNT) > 10000;

-- Find the total amount received for each loan status.

SELECT
    LOAN_STATUS,
    SUM(TOTAL_PYMNT) AS TOTAL_AMOUNT_RECEIVED,
    COUNT(*) AS TOTAL_APPLICATIONS
FROM LOAN_DATA
GROUP BY LOAN_STATUS;

-- Find the percentage contribution of each loan grade to the total number of loan applications

with info as (
SELECT GRADE ,
COUNT(*) AS NO_OF_APPLICATIONS_OF_GRADE
FROM LOAN_DATA
GROUP BY GRADE
),
APPI AS (
SELECT *,SUM(NO_OF_APPLICATIONS_OF_GRADE) OVER () AS TOTAL_NO_OF_APPLICATIONS
FROM INFO
)
SELECT GRADE , TOTAL_NO_OF_APPLICATIONS ,
NO_OF_APPLICATIONS_OF_GRADE ,
ROUND(NULLIF(NO_OF_APPLICATIONS_OF_GRADE,0)*100/TOTAL_NO_OF_APPLICATIONS,2) AS 
APPLICATION_PERCENTAGE
FROM APPI;

-- Highest Interest Rate by Grade

SELECT GRADE , MAX(INT_RATE) AS HIGHEST_INTEREST_RATE
FROM LOAN_DATA
GROUP BY GRADE;

-- Find loan applications where the borrower's annual income is above the overall average annual income

SELECT ï»¿id , ANNUAL_INC
FROM LOAN_DATA
WHERE ANNUAL_INC > (
    SELECT AVG(ANNUAL_INC)
    FROM LOAN_DATA
);

-- Find loans with installments above the average installment

SELECT ID, INSTALLMENT
FROM LOAN_DATA
WHERE INSTALLMENT > (
    SELECT AVG(INSTALLMENT)
    FROM LOAN_DATA
);

-- Find the number of loan applications for each combination of loan term and grade.

SELECT TERM , GRADE , 
COUNT(*) AS NO_OF_APPLICATIONS
FROM LOAN_DATA
GROUP BY TERM , GRADE ;

-- Find the top 3 loan purposes by total loan amount, from highest to lowest

SELECT PURPOSE ,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY PURPOSE
ORDER BY TOTAL_LOAN_AMOUNT DESC
LIMIT 3;

-- Rank individual loan applications by loan amount, from highest to lowest

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
LOAN_AMNT AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
)
SELECT * , 
RANK() OVER(ORDER BY TOTAL_LOAN_AMOUNT DESC) AS LOAN_RANK
FROM INFO;

-- Find the three highest loan amounts within each grade

WITH INFO AS (
    SELECT
        ï»¿id AS LOAN_ID,
        LOAN_AMNT AS TOTAL_LOAN_AMOUNT,
        GRADE
    FROM LOAN_DATA
),
RANKED_LOANS AS (
    SELECT *,
        RANK() OVER (
            PARTITION BY GRADE
            ORDER BY TOTAL_LOAN_AMOUNT DESC
        ) AS LOAN_RANK
    FROM INFO
)
SELECT *
FROM RANKED_LOANS
WHERE LOAN_RANK <= 3;

-- Calculate the running total of loan amounts, ordered by loan issue date

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
ISSUE_D AS ISSUE_DATE,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * , 
SUM(LOAN_AMOUNT) OVER (ORDER BY ISSUE_DATE,LOAN_ID) AS Running_total_loan_amount
FROM INFO
)
SELECT * FROM LOAN;

-- each loan application alongside the overall average loan amount

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * ,
AVG(LOAN_AMOUNT) OVER () AS Overall_average_loan_amount
FROM INFO 
)
SELECT * FROM LOAN;

-- Show loans where the loan amount is greater than the overall average loan amount

SELECT ï»¿id AS LOAN_ID,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
WHERE LOAN_AMNT > (
SELECT AVG(LOAN_AMNT)
FROM LOAN_DATA
);

-- Show each loan alongside the average loan amount for its grade

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
GRADE,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * ,
AVG(LOAN_AMOUNT) OVER (partition by GRADE) AS Average_loan_amount_for_that_grade
FROM INFO
)
SELECT * FROM LOAN;

-- Show each loan’s amount and the difference between that loan amount and the average loan amount for its grade

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
GRADE,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * ,
AVG(LOAN_AMOUNT) OVER (partition by GRADE) AS Average_loan_amount_for_that_grade
FROM INFO
),
DIFF AS (
SELECT * ,
(LOAN_AMOUNT -  Average_loan_amount_for_that_grade) AS Difference_from_grade_average
FROM LOAN 
)
SELECT * FROM DIFF;

-- Show each loan ranked by loan amount within its grade, from highest to lowest

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
GRADE,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * ,
RANK () OVER(partition by GRADE ORDER BY LOAN_AMOUNT DESC) AS Rank_within_grade
FROM INFO
)
SELECT * FROM LOAN;

-- Show only the top 3 ranked loans in each grade

WITH INFO AS (
SELECT ï»¿id AS LOAN_ID,
GRADE,
LOAN_AMNT AS LOAN_AMOUNT
FROM LOAN_DATA
),
LOAN AS (
SELECT * ,
RANK () OVER(partition by GRADE ORDER BY LOAN_AMOUNT DESC) AS Rank_within_grade
FROM INFO
)
SELECT * FROM LOAN
WHERE  Rank_within_grade <= 3;

-- Calculate the total loan amount for each combination of grade and term

SELECT 
GRADE,
TERM,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE,TERM;

-- Show each grade’s total loan amount and its rank within its term, from highest to lowest

WITH INFO AS (
SELECT 
GRADE,
TERM,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE,TERM
),
LOAN AS (
SELECT * ,
RANK() OVER (partition by TERM ORDER BY TOTAL_LOAN_AMOUNT DESC) AS Rank_within_term
FROM INFO
)
SELECT * FROM LOAN;

-- Show the grade with the highest total loan amount for each term 

WITH INFO AS (
SELECT 
GRADE,
TERM,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE,TERM
),
LOAN AS (
SELECT * ,
RANK() OVER (partition by TERM ORDER BY TOTAL_LOAN_AMOUNT DESC) AS Rank_within_term
FROM INFO
)
SELECT * FROM LOAN
WHERE  Rank_within_term = 1;

-- Count the number of loan applications for each grade and issue month

SELECT GRADE,
YEAR(ISSUE_D) AS YEAR,
MONTHNAME(ISSUE_D) AS MONTH_NAME,
COUNT(*) AS NO_OF_APPLICATIONS
FROM LOAN_DATA
GROUP BY YEAR(ISSUE_D), GRADE,MONTHNAME(ISSUE_D);

-- For each grade, show the monthly application count and its running total of applications over time

WITH INFO AS (
    SELECT
        GRADE,
        YEAR(ISSUE_D) AS YEAR,
        MONTH(ISSUE_D) AS MONTH,
        MONTHNAME(ISSUE_D) AS MONTH_NAME,
        COUNT(*) AS MONTHLY_APPLICATIONS
    FROM LOAN_DATA
    GROUP BY GRADE, YEAR(ISSUE_D), MONTH(ISSUE_D)
),
LOAN AS (
    SELECT *,
        SUM(MONTHLY_APPLICATIONS) OVER (
            PARTITION BY GRADE
            ORDER BY YEAR, MONTH
        ) AS Running_total_applications_for_that_grade
    FROM INFO
)
SELECT * FROM LOAN;

-- Calculate the average annual income for each combination of grade and home ownership

SELECT GRADE,
HOME_OWNERSHIP,
AVG(ANNUAL_INC) AS AVG_ANNUAL_INCOME
FROM LOAN_DATA
GROUP BY GRADE,HOME_OWNERSHIP;

-- Show each home-ownership type’s average annual income and its rank within its grade, from highest to lowest

WITH INFO AS (
SELECT GRADE,
HOME_OWNERSHIP,
AVG(ANNUAL_INC) AS AVG_ANNUAL_INCOME
FROM LOAN_DATA
GROUP BY GRADE,HOME_OWNERSHIP
),
LOAN AS (
SELECT * ,
RANK() OVER (partition by GRADE ORDER BY AVG_ANNUAL_INCOME DESC) AS Rank_within_grade
FROM INFO
)
SELECT * FROM LOAN;

-- Show the home-ownership type with the highest average annual income in each grade

WITH INFO AS (
SELECT GRADE,
HOME_OWNERSHIP,
AVG(ANNUAL_INC) AS AVG_ANNUAL_INCOME
FROM LOAN_DATA
GROUP BY GRADE,HOME_OWNERSHIP
),
LOAN AS (
SELECT * ,
RANK() OVER (partition by GRADE ORDER BY AVG_ANNUAL_INCOME DESC) AS Rank_within_grade
FROM INFO
)
SELECT * FROM LOAN
WHERE Rank_within_grade = 1;

-- Calculate each grade’s total loan amount and its percentage of the overall loan amount

WITH INFO AS (
SELECT GRADE,
SUM(LOAN_AMNT) AS TOTAL_LOAN_AMOUNT
FROM LOAN_DATA
GROUP BY GRADE
),
LOAN AS (
SELECT  * ,
ROUND(TOTAL_LOAN_AMOUNT*100/SUM(TOTAL_LOAN_AMOUNT) OVER (),2) AS Percentag_of_overall_loan_amount
FROM INFO 
)
SELECT * FROM LOAN;

-- Loan Status Summary by Grade

SELECT 
COUNT(*) 
AS TOTAL_NO_OF_APPLICATIONS,
CASE 
    WHEN 
        LOAN_STATUS = "FULLY PAID"
        THEN 1
        ELSE 0
        END AS 
        Number_of_fully_paid_loans,
CASE 
     WHEN
         LOAN_STATUS = "CHARGED OFF"
         THEN 1
         ELSE 0
         END AS 
         Number_of_charged_off_loans,
SUM(LOAN_AMNT) 
AS total_loan_AMOUNT
FROM 
LOAN_DATA
GROUP BY GRADE;