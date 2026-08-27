# SQL Exploratory Data Analysis — Lay-offs Dataset

## Project Overview

This project explores a lay-offs dataset using MySQL to identify patterns across companies, industries, countries, funding levels, and time.

The initial EDA was completed while following **Alex The Analyst's SQL EDA tutorial** as part of my SQL learning journey. I then extended the analysis with additional questions and checks to practice interpreting results and thinking critically about the data.

## Objectives

- Explore the distribution of lay-offs across companies, industries, and countries
- Analyze lay-offs over time
- Identify companies and industries with high lay-off counts
- Explore patterns within the Indian observations in the dataset
- Examine advanced-stage companies by country
- Explore company funding levels across countries
- Practice identifying potential biases and limitations in SQL-based analysis

## Skills Practiced

- Exploratory Data Analysis (EDA)
- `SELECT`, `WHERE`, `GROUP BY`, and `ORDER BY`
- Aggregate functions such as `COUNT()` and `AVG()`
- `COUNT(DISTINCT ...)`
- Common Table Expressions (CTEs)
- Window functions
- Date functions
- `CASE` expressions
- `JOIN` operations
- Handling `NULL` values
- Company-level aggregation
- Interpreting results and forming hypotheses

## Tools

- MySQL
- MySQL Workbench

## Dataset

The lay-offs dataset used in Alex The Analyst's SQL portfolio project.

## Key Analytical Considerations

### Dataset Coverage

Some observations in the dataset may be influenced by the number of companies represented from different countries. Therefore, raw lay-off totals should not automatically be interpreted as a measure of the overall severity of lay-offs in a country.

### India-Specific Analysis

The India-focused exploration looks at industries and company stages within the observations available in the dataset. Some patterns suggest possible hypotheses—for example, the concentration of lay-offs in the education sector—but the dataset alone cannot establish causality.

### Advanced-Stage Companies

The advanced-stage company comparison uses a `LEFT JOIN` so that countries with no advanced-stage companies remain in the analysis. An `INNER JOIN` would remove those countries and answer a narrower question.

### Funding Analysis

Company funding is first aggregated to the company level before calculating country-level averages. This prevents companies with multiple records from receiving disproportionate weight in the average.

## Additional Exploration

Beyond the guided EDA, I explored:

- Lay-offs in India by industry and company stage
- Advanced-stage companies across countries
- The proportion of advanced-stage companies by country
- Funding levels across countries
- Potential limitations created by repeated company records and join choices

## Project Status

**Guided Practice + Additional Exploration**

The core analysis was recreated while following Alex The Analyst's tutorial. Additional analysis was then performed to strengthen my understanding of SQL, EDA, and analytical reasoning.

## What I Learned

This project helped me move beyond simply writing SQL queries toward thinking about **what the query is actually measuring**.

In particular, I practiced:

- distinguishing companies from repeated company records
- understanding how `INNER JOIN` and `LEFT JOIN` change the population being analyzed
- recognizing that averages can be distorted when repeated records are not collapsed to the correct level
- separating observations and hypotheses from claims of causation
- considering dataset coverage and other limitations when interpreting results

## Future Improvements

As I continue developing my SQL and analytics skills, I plan to:

- perform similar EDA on independent datasets
- create more original analytical questions
- combine SQL with Excel, Python/Pandas, and Tableau
- eventually apply these skills to economics and public-policy datasets
- 
