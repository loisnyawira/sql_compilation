SELECT TOP (1000) [iso_code]
      ,[continent]
      ,[location]
      ,[date]
      ,[population]
      ,[total_cases]
      ,[new_cases]
      ,[new_cases_smoothed]
      ,[total_deaths]
      ,[new_deaths]
      ,[new_deaths_smoothed]
      ,[total_cases_per_million]
      ,[new_cases_per_million]
      ,[new_cases_smoothed_per_million]
      ,[total_deaths_per_million]
      ,[new_deaths_per_million]
      ,[new_deaths_smoothed_per_million]
      ,[reproduction_rate]
      ,[icu_patients]
      ,[icu_patients_per_million]
      ,[hosp_patients]
      ,[hosp_patients_per_million]
      ,[weekly_icu_admissions]
      ,[weekly_icu_admissions_per_million]
      ,[weekly_hosp_admissions]
      ,[weekly_hosp_admissions_per_million]
  FROM [PortfolioProject].[dbo].[CovidDeaths]


  select 
      [location]
       ,[date]
      ,[total_cases]
      ,[new_cases]
      ,[total_deaths]
      ,[population]
FROM [PortfolioProject].[dbo].[CovidDeaths]
order by 1,2

--Total cases Vs Total deaths  in percentage 
--likelihood of dying if you contracted covid in poland as a percentage 

 select 
      [location]
       ,[date]
       ,[total_deaths]
      ,[total_cases]
      ,CAST(total_deaths * 1.0 / NULLIF(total_cases, 0) AS DECIMAL(10,8))*100  AS death_percentage
      ,[population]
FROM [PortfolioProject].[dbo].[CovidDeaths]
Where location = 'Poland'
order by 1,2


-- looking at the total cases Vs the population
-- what percentage of the population got Covid 
select 
      [location]
       ,[date]
       ,[total_cases]
       ,[population]
       ,CAST(total_cases * 1.0 / NULLIF(population, 0) AS DECIMAL(10,8))*100  AS death_percentage
   
FROM [PortfolioProject].[dbo].[CovidDeaths]
Where location = 'Poland'
order by 1,2

--country with the highest rate of infection as compared to the population
select 
        [location]
       ,[population]
       ,MAX (total_cases) AS highestInfectionCount
       ,MAX (CAST(total_cases * 1.0 / NULLIF(population, 0) AS DECIMAL(10,8)) )*100  AS PercentPopulationInfected
   
FROM [PortfolioProject].[dbo].[CovidDeaths]
Group by location,population
order by PercentPopulationInfected desc

--countries with the highest death counts per population

select 
      [location]
      ,MAX (total_deaths) AS TotalDeathCount
      FROM [PortfolioProject].[dbo].[CovidDeaths]
         where continent is  null
      group by location
      order by TotalDeathCount desc
  
  select 
      [continent]
      ,MAX (total_deaths) AS TotalDeathCount
      FROM [PortfolioProject].[dbo].[CovidDeaths]
         where continent is not null
      group by continent
      order by TotalDeathCount desc
  
  --GLOBAL NUMBERS 
  --continents with the highest death count 

 select 
     SUM (new_cases) as total_cases ,
        SUM(new_deaths) AS total_deaths ,
       CASE 
        WHEN SUM(new_cases) > 0 
        THEN (SUM(CAST(new_deaths AS DECIMAL(18,4))) * 100.0) / SUM(new_cases)
        ELSE 0 
    END AS death_percentage
     FROM [PortfolioProject].[dbo].[CovidDeaths]
--Where location = 'Poland'
where continent is not null
--group by date
order by 1,2

--looing at the total population Vs. the vacinations

SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations  , 
    SUM(vac.new_vaccinations ) OVER (PARTITION BY dea.location order by dea.location , dea.date) 
FROM [PortfolioProject].[dbo].[CovidDeaths] dea JOIN [PortfolioProject].[dbo].[CovidVaccinations] vac
    ON dea.location = vac.location
    AND dea.date = vac.date
      where dea.continent is not null
    order by 2,3
  

  SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations  , 
    SUM(vac.new_vaccinations ) OVER (PARTITION BY dea.location order by dea.location , dea.date) as RollingPeopleVaccinated 
   -- (RollingPeopleVaccinated / population)* 100 
FROM [PortfolioProject].[dbo].[CovidDeaths] dea JOIN [PortfolioProject].[dbo].[CovidVaccinations] vac
    ON dea.location = vac.location
    AND dea.date = vac.date
      where dea.continent is not null
    order by 2,3
  
  --creating View to store data for later visualizations

  Create View PercentPopulationVaccinated as
   SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations  , 
    SUM(vac.new_vaccinations ) OVER (PARTITION BY dea.location order by dea.location , dea.date) as RollingPeopleVaccinated 
   -- (RollingPeopleVaccinated / population)* 100 
FROM [PortfolioProject].[dbo].[CovidDeaths] dea JOIN [PortfolioProject].[dbo].[CovidVaccinations] vac
    ON dea.location = vac.location
    AND dea.date = vac.date
      where dea.continent is not null
   -- order by 2,3


     SELECT * 
     FROM PercentPopulationVaccinated