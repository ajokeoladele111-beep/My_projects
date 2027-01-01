SELECT * 
FROM layoffs;



-- 1.REMOVE DUPLICATE 
-- 2.STANDARDIZE THE DATA 
-- 3.Null Values or blank values 
-- 4.Remove any columns



SELECT *
INTO _layoffs_staging
FROM layoffs;

SELECT * FROM layoffs_staging;




SELECT *, 
ROW_NUMBER() OVER(
PARTITION BY company, [location], total_laid_off, percentage_laid_off,[date] ORDER BY (SELECT NULL)) AS row_num
FROM layoffs_staging;

WITH duplicate_cte AS
(
SELECT *, 
ROW_NUMBER() OVER(
PARTITION BY company, [location], total_laid_off, percentage_laid_off,[date], stage, country,
funds_raised_millions ORDER BY (SELECT NULL)) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte 
WHERE row_num > 1;

SELECT *
FROM layoffs_staging 
WHERE company = 'casper';











CREATE TABLE [dbo].[layoffs_staging4]
(
	[company] [nvarchar](255) NOT NULL,
	[location] [nvarchar](255) NOT NULL,
	[industry] [nvarchar](255) NULL,
	[total_laid_off] [nvarchar](255) NULL,
	[percentage_laid_off] [nvarchar](255) NULL,
	[date] [nvarchar](255) NOT NULL,
	[stage] [nvarchar](255) NOT NULL,
	[country] [nvarchar](255) NOT NULL,
	[funds_raised_millions] [nvarchar](255) NULL,
	[row_num]  [INT] 
) ON [PRIMARY]
GO


SELECT *
FROM layoffs_staging3
WHERE row_num > 1;


INSERT INTO layoffs_staging3
SELECT *, 
ROW_NUMBER() OVER(
PARTITION BY company, [location], total_laid_off, percentage_laid_off,[date] ORDER BY (SELECT NULL)) AS row_num
FROM layoffs_staging;


DELETE
FROM layoffs_staging3
WHERE row_num > 1;


SELECT *
FROM layoffs_staging3;



--- STANDARDIZING DATA

SELECT company, TRIM(COMPANY)  
FROM layoffs_staging3;


UPDATE layoffs_staging3
SET company =TRIM(company);

SELECT DISTINCT industry
FROM layoffs_staging3
;

UPDATE layoffs_staging3
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT country, TRIM(TRAILING '.' FROM Country)
FROM layoffs_staging3
ORDER BY 1;

UPDATE layoffs_staging3
SET country =TRIM(TRAILING '.' FROM Country)
WHERE country LIKE 'United States%';

SELECT * 
FROM layoffs_staging3;


UPDATE layoffs_staging3
SET total_laid_off = NULL
WHERE total_laid_off ='NULL';

SELECT total_laid_off
FROM layoffs_staging3
WHERE total_laid_off = NULL;

UPDATE layoffs_staging3
SET    percentage_laid_off = NULL
WHERE percentage_laid_off ='NULL';

SELECT COUNT(*) AS real_nulls
FROM layoffs_staging3
WHERE percentage_laid_off IS NULL;

UPDATE layoffs_staging3
SET    funds_raised_millions = NULL
WHERE funds_raised_millions ='NULL';


SELECT COUNT(*) AS real_nulls
FROM layoffs_staging3
WHERE funds_raised_millions IS NULL;


SELECT total_laid_off 
FROM layoffs_staging3
WHERE total_laid_off IS NOT NULL
AND TRY_CONVERT(INT, total_laid_off) IS NULL;



ALTER TABLE layoffs_staging3
ALTER COLUMN total_laid_off INT;



ALTER TABLE layoffs_staging3
ALTER COLUMN percentage_laid_off FLOAT;

ALTER TABLE layoffs_staging3
ALTER COLUMN funds_raised_millions FLOAT;


UPDATE layoffs_staging3
SET [date] = NULL
WHERE [date] = 'NULL';

ALTER TABLE layoffs_staging3
ALTER COLUMN  [date] DATE;

SELECT *
FROM layoffs_staging3;



SELECT t1.industry, t2.industry
FROM layoffs_staging3 AS t1
JOIN layoffs_staging3 AS t2
   ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = ' ')
AND t2.industry IS NOT NULL;


UPDATE t1
SET t1.industry = t2.industry 
FROM  layoffs_staging3 t1
JOIN  layoffs_staging3 t2
   ON t1.company = t2.company 
WHERE (t1.industry IS NULL OR t1.industry = ' ')
AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging3
WHERE company LIKE 'Bally%';


DELETE
FROM layoffs_staging3
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;



ALTER TABLE layoffs_staging3
DROP COLUMN row_num;

SELECT *
FROM layoffs_staging3;






--Exploratory Data Analysis


SELECT MAX(total_laid_off),MAX(percentage_laid_off)
FROM layoffs_staging3;

SELECT *
FROM layoffs_staging3
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;






SELECT MIN([DATE]),MAX([DATE])
FROM layoffs_staging3;


SELECT YEAR([date]) AS Year_laid_off, SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_staging3
GROUP BY YEAR([date])
ORDER BY 1 DESC;





SELECT stage AS Stage, SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_staging3
GROUP BY stage
ORDER BY 2 DESC;



SELECT Company AS Company, AVG(percentage_laid_off) AS percentage_laid_off
FROM layoffs_staging3
GROUP BY company
ORDER BY 2 DESC;



SELECT *
FROM layoffs_staging3;




SELECT SUBSTRING(CAST([date] AS VARCHAR(10)), 1, 7) AS [month],
SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_staging3
WHERE [date] IS NOT NULL
GROUP BY SUBSTRING(CAST([date] AS VARCHAR(10)), 1, 7)
ORDER BY 1 ASC;


WITH Rolling_Total AS
(
SELECT SUBSTRING(CAST([date] AS VARCHAR(10)), 1, 7) AS [month],
SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_staging3
WHERE [date] IS NOT NULL
GROUP BY SUBSTRING(CAST([date] AS VARCHAR(10)), 1, 7)
ORDER BY 1 ASC
)

SELECT [month],SUM(total_laid_off_sum) OVER()
FROM Rolling_Total;