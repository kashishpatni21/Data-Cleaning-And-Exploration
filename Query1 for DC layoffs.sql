-- DATA CLEANING --

SELECT * FROM layoffs;

CREATE TABLE layoffs_staging LIKE layoffs;


INSERT layoffs_staging 
SELECT * FROM layoffs;
SELECT * FROM layoffs_staging;

-- CHECKING FOR DUPLICATES
WITH duplicate_cte AS(
SELECT *, ROW_NUMBER() 
OVER(PARTITION BY company, location, industry, percentage_laid_off, date, stage, country, funds_raised_millions) 
AS row_num FROM layoffs_staging
)
SELECT * FROM duplicate_cte WHERE row_num>1;				-- this will tell us whether there are multiple/duplicates

-- You can't delete/update using a CTE.

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


SELECT * FROM layoffs_staging2 
WHERE row_num>1;

INSERT INTO layoffs_staging2
SELECT *, ROW_NUMBER() 
OVER(PARTITION BY company, location, industry, percentage_laid_off, date, stage, country, funds_raised_millions) 
AS row_num FROM layoffs_staging;

DELETE
FROM layoffs_staging2 
WHERE row_num>1;

SELECT * FROM layoffs_staging2 
WHERE row_num>1;


-- STANDARDISING THE DATA -- 

SELECT company, (trim(company)) from layoffs_staging2;

UPDATE layoffs_staging2 
SET company=TRIM(company);

SELECT * from layoffs_staging2 WHERE industry IS NULL OR industry="";

UPDATE layoffs_staging2
SET industry='CRYPTO'
WHERE industry LIKE '%Crypto%';

SELECT distinct(COUNTRY), TRIM(TRAILING '.' FROM country) from layoffs_staging2 ORDER BY 1;

UPDATE layoffs_staging2 
SET country=TRIM(TRAILING '.' FROM country) 
WHERE country LIKE 'United States%';


SELECT 
`date`
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET date=str_to_date(`date` , '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;


-- HANDLING NULL VALUES

SELECT * FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

UPDATE layoffs_staging2
SET industry = NULL 
WHERE industry="";

SELECT * FROM layoffs_staging2
WHERE industry IS NULL 
OR industry='';

SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company=t2.company
WHERE (t1.industry IS NULL )
AND t2.industry IS NOT NULL;
 
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 T2
ON t1.company=t2.company
SET t1.industry=t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2
SET industry = NULL 
WHERE industry="";


ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT * from layoffs_staging2;

-- I've Accidentally deleted the total laid off and percentage laid off over here and That's why we work on multiple tables and keep the copy of original
--  table and also make sure that you do not drop any tables until and unless you're sure about it Now I can't 
--  recover that again so make sure you know that 

