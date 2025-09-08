SELECT * 
  FROM Portfolio_pro..CovDeath
  order by 3,4

 --SELECT * 
 -- FROM Portfolio_pro..CovVacci
 -- order by 3,4

 --select data that we are going to be using

SELECT  location, date, total_cases, new_cases, total_deaths, population
  FROM Portfolio_pro..CovDeath
  order by 1,2

  --Looking at Total Cases vs Total Deaths
  --show likelihood of dying if you contract covid in
  select Location, 
			date ,
			total_cases, 
			total_deaths,
			(cast(total_deaths as float)/total_cases)*100 DeathPercentage
  from Portfolio_pro.dbo.CovDeath
  where location like '%States%'
  order by 1,2

 --Looking at Total case vs Population
 --show what percentage of population got covid+
 select Location,
		date,
		total_cases,
		population,
		cast((total_cases *1.0/population)*100 as decimal(10,5)) PercentPopulationInfected
from Portfolio_pro..CovDeath
--where location like '%states%'
order by 1,2

--Looking at countries with highest Infection Rate compared to Population
select 
	Location,
	Population,
    max(total_cases) as HighestInfectionCount,
	cast(max((total_cases*1.0/population))*100 as decimal(10,2)) as PercentPopulationTnfected
from Portfolio_pro..CovDeath
group by location , population --if not be aggregate func must be in group by
order by 4 Desc

--showing Countrues with highest Death Count per Population
--33.15
select Location,
	   population,
	   max(total_deaths) as TotalDeathsCount,
	   cast(max(total_deaths*1.0/population)*100 as decimal(10,5)) DeatCountperPopulation
from Portfolio_pro..CovDeath
where continent is not null 
group by location,population  
order by 4 desc

--Let's Break things down by continent

select location ,
	   max(total_deaths) TotalDeathCount
from Portfolio_pro..CovDeath
where continent is null
group by location
order by 2 desc

--select  continent,
--	    location,
--		max(total_deaths)
--from Portfolio_pro..CovDeath
--where location in ('United States' , 'Canada')
--group by location ,continent
--order by location


--showing continent with the highest deat count per population

select location,
	   max(total_deaths) 
from Portfolio_pro..CovDeath
where continent is null
group by location
order by 2 desc

select continent,
	   max(total_deaths) totaldeath
from Portfolio_pro..CovDeath
where continent is not null
group by continent
order by 2 desc

--global number
select      date ,
			sum(new_cases) total_cases, 
			sum(new_deaths) roral_deaths,
			cast((sum(new_deaths*1.0)/SUM(new_cases))*100 as decimal(10,5))  as DeathPercentage
  from Portfolio_pro.dbo.CovDeath
  --where location like '%States%'
  where continent is not null
  group by date
  order by 1,2

  select 	sum(new_cases) total_cases, 
			sum(new_deaths) roral_deaths,
			cast((sum(new_deaths*1.0)/SUM(new_cases))*100 as decimal(10,5))  as DeathPercentage
  from Portfolio_pro.dbo.CovDeath
  --where location like '%States%'
  where continent is not null
  --group by date
  order by 1,2


  --looking t total Population vs Vccinaiton
select dea.continent,
	   dea.location,
	   dea.date,
	   dea.population,
	   vac.new_vaccinations,
	   sum(vac.new_vaccinations*1.0) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated,
	   (RollingPeopleVaccinated/population)*100
from Portfolio_pro..CovDeath as dea
join  Portfolio_pro..CovVacci as vac
on dea.location  =  vac.location
and cast(dea.date as date) = cast(vac.date as date)
where dea.continent is not null
order by 2,3
	
--select dea.continent,
--	   dea.location,
--	   dea.date,
--	   dea.population,
--	   vac.new_vaccinations,
--	   sum(vac.new_vaccinations*1.0) over (Partition by dea.location order by dea.date)
--from Portfolio_pro..CovDeath as dea
--join  Portfolio_pro..CovVacci as vac
--on dea.location  =  vac.location
--and cast(dea.date as date) = cast(vac.date as date)
--where dea.continent is not null
--order by 2,3
	

select * from Portfolio_pro..CovVacci
select * from Portfolio_pro..CovDeath

--use CTE Common Table Expression

with PopvsVac (Continent,Location,Date,Population,New_vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent,
	   dea.location,
	   dea.date,
	   dea.population,
	   vac.new_vaccinations,
	   sum(vac.new_vaccinations*1.0) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from Portfolio_pro..CovDeath as dea
join  Portfolio_pro..CovVacci as vac
on dea.location  =  vac.location
and dea.date = vac.date 
where dea.continent is not null
--order by 2,3
)
select *,
	   (RollingPeopleVaccinated/population)*100
from PopvsVac

--Temp table
drop table #PercentPopulationVaccinated

create table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
select dea.continent,
	   dea.location,
	   dea.date,
	   dea.population,
	   vac.new_vaccinations,
	   sum(vac.new_vaccinations*1.0) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from Portfolio_pro..CovDeath as dea
join  Portfolio_pro..CovVacci as vac
on dea.location  =  vac.location
and dea.date = vac.date 
--where dea.continent is not null
--order by 2,3

select *,
	   (RollingPeopleVaccinated/population)*100
from #PercentPopulationVaccinated


--creating view to store data for later visualizations
drop view PercentPopulationVaccinated
use Portfo
+lio_pro;
go
create View PercentPopulationVaccinated as
select dea.continent,
	   dea.location,
	   dea.date,
	   dea.population,
	   vac.new_vaccinations,
	   sum(vac.new_vaccinations*1.0) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from Portfolio_pro..CovDeath as dea
join  Portfolio_pro..CovVacci as vac
on dea.location  =  vac.location
and dea.date = vac.date 
where dea.continent is not null
--order by 2,3

select * 
from PercentPopulationVaccinated