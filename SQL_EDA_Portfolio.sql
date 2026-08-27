-- =========================================================
-- SQL EXPLORATORY DATA ANALYSIS (EDA) PROJECT
-- =========================================================
-- Dataset: Layoffs
-- Tool: MySQL / MySQL Workbench
--
-- This project explores lay-off patterns across companies,
-- industries, countries and time periods.
--
-- The initial analysis was completed while following
-- Alex The Analyst's SQL EDA tutorial.
-- Additional analysis was then explored independently to practice asking and
-- investigating data-driven questions.
-- =========================================================

# EDA PROJECT 

-- Here, we do not have any particular agenda, we are just exploring the dataset and looking for anything meaningful we can derive from it

SELECT company, `date`, MAX(total_laid_off) -- this shows the biggest lay-offs among the dataset along with the respective company and the day of the lay-off
FROM layoffs_staging2
GROUP BY company, `date`
ORDER BY MAX(total_laid_off) DESC;

SELECT *                      -- this gives all the companies that laid off 100% of their employees i.e, WENT UNDER
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

SELECT *, 
FLOOR (total_laid_off/percentage_laid_off) AS total_workforce_atp  -- This gives the DB along with the total workforce employed at the moment of lay-off
FROM layoffs_staging2                                              -- for this we use FLOOR(a/b) to acheive floor division without fractions, we can't use // here like python                                 
WHERE total_laid_off = 12000
ORDER BY total_laid_off;

# TIMELINE OF THE DATASET
SELECT MAX(`DATE`), MIN(`DATE`)
FROM layoffs_staging2;

# LAY-OFFS BY COMPANY
SELECT company, SUM(total_laid_off)   -- this gives total employees laid off by each company
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- we can see, google's total lay-off is 12,000 people, which is ALSO the max lay-off done by google
-- so we can say that google only laid off employees once during the timeline of this dataset

# LAY-OFFS BY INDUSTRY
SELECT industry, SUM(total_laid_off)   -- this gives total employees laid off by each industry
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

-- 

# LAY-OFFS BY COUNTRY
SELECT country, SUM(total_laid_off)   -- this gives total employees laid off by each country
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

-- clearly, the US has by far the highest amount of lay-offs
-- but the dataset can be biased - having more US companies, so naturally, it'll show more lay-offs in the US
-- WE SHOULD CHECK AND CONFIRM IT

SELECT country, COUNT(company)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

-- The result supports the initial observation.
-- As expected, the dataset contains quite a lot of US-based companies (much more than companies of other countries)
-- so it was natural to see a higher number of lay-offs in the US as compared to other countries

# LAY-OFFS BY THE YEAR
SELECT YEAR(`date`), SUM(total_laid_off)   -- this gives total employees laid off by each year
FROM layoffs_staging2
GROUP BY YEAR(`date`) 
ORDER BY 2 DESC;
 
-- here, we used the YEAR() fn - it extracts the year from a datetime value in a date column

-- USING EXTRACT
SELECT EXTRACT(YEAR FROM `date`), SUM(total_laid_off)   -- SAME RESULT
FROM layoffs_staging2
GROUP BY EXTRACT(YEAR FROM `date`) 
ORDER BY 2 DESC;

WITH month_count AS 
(
SELECT EXTRACT(YEAR FROM `date`) AS year, EXTRACT(MONTH FROM `date`) AS month, SUM(total_laid_off) AS total_layoffs    
FROM layoffs_staging2
GROUP BY EXTRACT(YEAR FROM `date`), EXTRACT(MONTH FROM `date`)
ORDER BY 1,2
)
SELECT year, COUNT(month)     -- This gives the total number of months each year contains in this dataset
FROM month_count
GROUP BY year; 

-- From our earlier query, we know that the dataset contains only 3 months of observations for 2023
-- Despite this short observation period, recorded lay-offs in these 3 months
-- are already substantial relative to the full-year 2022 figure

# PROGRESSION OF LAY-OFFS OVER THE PERIOD OF THE DATASET
-- this uses a rolling total to show the progression
-- we will use the months to group the data since doing so by the dates would make the result too large

WITH Rolling_Total AS
(
SELECT SUBSTRING(`date`,1,7) AS `month`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY SUBSTRING(`date`,1,7)
ORDER BY 1 ASC
)
SELECT `month`, total_layoffs, SUM(total_layoffs) OVER(ORDER BY `month`) AS rolling_total
FROM Rolling_Total;

-- from the result, we can see that over the course of 3 years - starting with almost 9,000 lay-offs - we have almost 380,000 lay-offs by the end of the period 

-- An alternative approach is to DO THIS USING DATE_TRUNC()
-- HOWEVER, IT WON'T WORK IN MYSQL BEC DATE_TRUNC DOES NOT EXIST IN MYSQL; CAN WORK IN OTHER SQLs

-- WITH Rolling_Total AS
-- (
-- SELECT DATE_TRUNC('month', `date`) AS `month`,
-- SUM(total_laid_off) AS total_layoffs
-- FROM layoffs_staging2
-- WHERE DATE_TRUNC('month', `date`) IS NOT NULL
-- GROUP BY DATE_TRUNC('month', `date`)
-- ORDER BY 1 ASC
-- )
-- SELECT `month`, total_layoffs, SUM(total_layoffs) OVER(ORDER BY `month`) AS rolling_total
-- FROM Rolling_Total;


-- This approach is not supported in MySQL, but from our earlier analysis, we saw -
-- 2021 was by far the year with the least amount of layoffs - around 15,000
-- as compared to : 2020 - 80k, 2022 - 160k, 2023 - 125k
-- which we have seen already when we did layoffs by year

# LAY-OFFS BY COMPANY PER YEAR
-- we want to see the top-5 companies that laid-offs employees in each year

SELECT company, SUM(total_laid_off)   -- this gives total employees laid off by each company
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT company, YEAR(`date`) AS `year`, SUM(total_laid_off)   -- this gives total employees laid off by each company
FROM layoffs_staging2                                         -- along with the year of lay-off
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

-- we will use this query above to make a CTE

WITH Company_Year AS 
(
SELECT company, YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2                                         
GROUP BY company, YEAR(`date`)
),
Company_Year_Ranking AS 
(
SELECT *, DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_layoffs DESC ) AS Rankings
FROM Company_Year
WHERE `year` IS NOT NULL
)
SELECT *
FROM Company_Year_Ranking
WHERE Rankings <= 5;

-- HERE, the 1st CTE returns the company, the specific year and the total lay-offs made by that company in that year
-- The 2nd CTE returns a Ranking column along with the results of the 1st CTE 
-- the ranking is based on the YEARS, i.e it shows rankings of companies that laid-off in that particular year
-- Ex. - it'll show 2020 and the top 5 companies by lay-offs in 2020, similarly for 2021, it'll show the top-5 companies that laid-off
-- So basically, we have PARTITIONED the rankings by the YEARS
-- AND we have ORDERED the rankings by the Total lay-offs in DESCENDING order so that the highest lay-off in a particular year (and the corresponding company) gets rank 1 and so on

-- lastly, we ran a WHERE-filter on the Rankings and chose only ranks less than 5, i.e THE TOP 5 ranks (with the highest lay-offs)

-- FINDINGS : TOP 5 in 2020 - uber, booking.com, groupon, swiggy, airbnb 

-- Project analysis completed.

-- Guided EDA section completed.


-- =========================================================
-- ADDITIONAL ANALYSIS
-- =========================================================

SELECT *
FROM layoffs_staging2
ORDER BY company;

-- TRENDS IN INDIA
SELECT *
FROM layoffs_staging2
WHERE country = 'India';

-- Lay-offs in India by Industry
SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
WHERE country ='India'
GROUP BY industry
ORDER BY 2 DESC;

-- Between 2020-03 and 2023-03, companies in the EDUCATION sector ranks 1st in terms of total lay-offs
-- followed by Transportation sector at 2nd and Food sector at 3rd

-- Incidentally, this was also the time period where the world was coming out of global lockdowns due to covid
-- Huge lay-offs in the  education sector COULD highlight that post-pandemic normalization may have affected companies that
-- experienced rapid expansion during the COVID-19 period.

-- This hypothesis should be tested BY CHECKING THE TIMELINE OF LAYOFFS IN THIS SECTOR IN INDIA

SELECT YEAR(`date`) AS `YEAR`, SUM(total_laid_off) AS total_layoffs_in_year
FROM layoffs_staging2
WHERE country = 'India' AND industry = 'Education'
GROUP BY YEAR(`date`)
ORDER BY 1;

-- as we can see, most of the lay-offs here happened in 2022
-- which is around the time when the country started easing lockdowns 
-- and allowing activities to be conducted as they normally would be

-- CAUTION: This dataset alone cannot establish causality, so the hypothesis would need
-- to be tested using additional industry and company-level data.

-- Location data of Indian companies in the dataset
SELECT location, COUNT(*)
FROM layoffs_staging2
WHERE country = 'India'
GROUP BY location;

-- EDA TO-DO 
-- 1. COMPARE COUNTRIES BASED ON THE NUMBER OF COMPANIES IN ADVANCED STAGES
-- 2. COMPARE COUNTRIES BASED ON THE AVERAGE FUNDS RAISED BY ITS COMPANIES (possibility of finding a correlation with the first task here)

-- =========================================================
-- 1. ADVANCED-STAGE COMPANY COMPARISON
-- =========================================================
SELECT DISTINCT stage
FROM layoffs_staging2
WHERE stage IS NOT NULL
ORDER BY stage;

SELECT *
FROM layoffs_staging2
WHERE stage IN ('Post-IPO', 'Acquired', 'Private Equity', 'Subsidiary', 'Series H', 'Series I', 'Series J')
ORDER BY total_laid_off DESC;

-- Advanced stages are - Post-IPO, Acquired, Private Equity, Subsidiary, Series - H,I,J

SELECT country, COUNT(DISTINCT company) AS Advanced_stage_companies
FROM layoffs_staging2
WHERE stage IN ('Post-IPO', 'Acquired', 'Private Equity', 'Subsidiary', 'Series H', 'Series I', 'Series J')
GROUP BY country
ORDER BY 2 DESC;

-- As expected, both USA and India (most number of companies in this dataset) are also the ones with the most number of companies in advanced stages
-- a better comparison b/w countries would be the percentage of companies in advanced stages out of total number of companies from that country in this dataset
-- HOWEVER, we must keep in mind that this dataset shows only the layoff trends, and should not be used to compare business environments in each country - especially when the sample size here is biased towards a few nations 

SELECT * FROM LAYOFFS_STAGING2 WHERE COUNTRY  = 'India' AND stage NOT IN ('Post-IPO', 'Acquired', 'Private Equity', 'Subsidiary', 'Series H', 'Series I', 'Series J')
   OR stage IS NULL;
-- just to check India's advanced stage and rest of the companies ; found out that there is 1 company with NULL stage

-- percentage of advanced stage companies as a share of total companies from a country
WITH company_per_country AS
(
SELECT country, COUNT(DISTINCT company) AS total_companies
FROM layoffs_staging2
GROUP BY country
),
advancedco_per_country AS
(
SELECT country, COUNT(DISTINCT company) AS Advanced_stage_companies
FROM layoffs_staging2
WHERE stage IN ('Post-IPO', 'Acquired', 'Private Equity', 'Subsidiary', 'Series H', 'Series I', 'Series J')
GROUP BY country 
)

SELECT CPC.country, CPC.total_companies, APC.Advanced_stage_companies, (APC.Advanced_stage_companies/CPC.total_companies) AS percentage_of_Advanced_com 
FROM company_per_country AS CPC
LEFT JOIN advancedco_per_country AS APC
	ON CPC.country = APC.country
ORDER BY 4 DESC;

-- =========================================================
-- A LEFT JOIN is used so countries with zero advanced-stage
-- companies remain in the comparison. COALESCE represents
-- those missing matches as zero.
--
-- An INNER JOIN would exclude such countries and therefore
-- answer a narrower question: the proportion among countries
-- that have at least one advanced-stage company.
-- ADDITIONAL ANALYSIS
-- ========================================================= 
    
-- with an INNER JOIN, we only get countries THAT have advanced stage companies (an unintentional but meaningful filter is applied, keeping the rest of the countries out when we need to compare percentage of advanced stage companies)
-- FROM THE RESULT (IGNORING countries with only 1 company in the dataset),we can observe that -
-- Netherlands and Sweden have a large percentage of their companies in the advance stages, despite not having many companies in this set
-- USA and UK are the only meaningful competitors ahead of India with 34% and 25% of advanced stage companies respectively
-- Finland, UAE, and Ireland are ignored since they do not have as many companies, despite having a good score
-- as The initial hypothesis was, UK outperformed India in this case, despite having much fewer companies overall
-- Australia and Israel are not too far behind India's score, despite having almost 100 less companies than India

-- AGAIN, this is only a dataset for lay-off trends; not to be used as a good judge of business enivronments in these countries

-- =========================================================
-- 2. AVERAGE FUNDS RAISED BY COMPANIES COMPARISON
-- =========================================================
WITH company_funding AS
(
    -- Collapse repeated company records to one company-level funding value.
    -- MAX() is used because the funding amount is repeated across the company's
    -- records in this dataset.
    SELECT
        country,
        company,
        MAX(funds_raised_millions) AS funds_raised_millions
    FROM layoffs_staging2
    GROUP BY country, company
)

SELECT
    country,
    COUNT(DISTINCT company) AS total_companies,
    AVG(funds_raised_millions) AS avg_funds_raised_mln
FROM company_funding
GROUP BY country
ORDER BY total_companies DESC;

-- =========================================================
-- EDA IS COMPLETE
-- =========================================================