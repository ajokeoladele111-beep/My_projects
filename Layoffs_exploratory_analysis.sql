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