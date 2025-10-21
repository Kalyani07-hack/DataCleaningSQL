-- Data cleaning

-- remove duplicates
-- standardized the data
-- null values or blank values
-- remove any column

select *
from layoffs;

create table layout_staging
like layoffs;

select * 
from layout_staging;

insert layout_staging
select * 
from layoffs;

select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country,funds_raised_millions) as row_num
from layout_staging;


-- removing duplicate
with duplicate_cte as
(
select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layout_staging
)
delete
from duplicate_cte
where row_num > 1;

select * 
from layout_staging
where company= 'Blue Apron';

CREATE TABLE `layout_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * 
from layout_staging2
where row_num > 1;

insert into layout_staging2
(
select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country,funds_raised_millions) as row_num
from layout_staging
);

delete
from layout_staging2
where row_num > 1;

select * 
from layout_staging2;



-- standardizing data

-- trim
select company, TRIM(company)
from layout_staging2;

update layout_staging2
set company = trim(company);


select distinct industry
from layout_staging2
order by 1;

select * 
from layout_staging2
where industry  like 'Crypto%';


update layout_staging2
set industry = 'Crypto'
where industry  like 'Crypto%';


select distinct country
from layout_staging2
order by 1;


select distinct country, TRIM(TRAILING '.' from country)
from layout_staging2
order by 1;

update layout_staging2
set country = TRIM(TRAILING '.' from country)
where country like 'United States%';


select `date`,
str_to_date(`date`, '%m/%d/%Y')
from layout_staging2;


update layout_staging2
set `date` = str_to_date(`date`, '%m/%d/%Y');


alter table layout_staging2
modify column `date` DATE;



-- remove null values 

select *
from layout_staging2
where industry is null or industry = '';


select * 
from layout_staging2
where company = 'airbnb';


update layout_staging2
set industry = null
where industry = '';


select t1.industry,t2.industry
from layout_staging2 as t1
join layout_staging2 as t2
	on t1.company = t2.company
where t1.industry is null
and t2.industry is not null;


update layout_staging2 as t1
join layout_staging2 as t2
	on t1.company = t2.company
set  t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;


select *
from  layout_staging2
where company = "Bally's Interactive";



-- remove any column

select * 
from layout_staging2
where total_laid_off is null
and percentage_laid_off is null;


delete 
from layout_staging2
where total_laid_off is null
and percentage_laid_off is null;


alter table layout_staging2
drop column row_num;


rename table layout_staging to layoffs_staging;
rename table layout_staging2 to layoffs_staging2;


