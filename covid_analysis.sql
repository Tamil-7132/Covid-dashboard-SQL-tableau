select*
from ProjectPortfolio..CovidDeaths
where continent is not null
order by 3,4

----select*
--from ProjectPortfolio..CovidVaccinations
--order by 3,4

--select data that we are going to be using

select location,date,total_cases,new_cases,total_deaths,population
from ProjectPortfolio..CovidDeaths
where continent is not null
order by 1,2

--looking at total cases vs total deaths


select location,date,total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from ProjectPortfolio..CovidDeaths
where location like '%states%'
and continent is not null
order by 1,2

--looking at total cases vs population

select location,population,MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as PercentPopulationInnfected
from ProjectPortfolio..CovidDeaths
--where location like '%states%'
group by location,population
order by PercentPopulationInnfected desc

select location,MAX(cast(total_deaths as int)) as TotalDeathCount
from ProjectPortfolio..CovidDeaths
--where location like '%states%'
where continent is not null
group by location
order by TotalDeathCount desc
---

select continent,MAX(cast(total_deaths as int)) as TotalDeathCount
from ProjectPortfolio..CovidDeaths
--where location like '%states%'
where continent is not null
group by continent
order by TotalDeathCount desc

--showing continents with the highest death count per population
---

select continent,MAX(cast(total_deaths as int)) as TotalDeathCount
from ProjectPortfolio..CovidDeaths
--where location like '%states%'
where continent is not null
group by continent
order by TotalDeathCount desc

--GLOBAL

select sum(new_cases) as total_cases,sum(cast(new_deaths as int)) as total_deaths,sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from ProjectPortfolio..CovidDeaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2 

--looking at total Population vs Vaccinations

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths dea
join ProjectPortfolio..CovidVaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
	where dea.continent is not null
order by 2,3

--use cte

with PopvsVac (continent,location,date,population,new_vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths dea
join ProjectPortfolio..CovidVaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
	where dea.continent is not null
--order by 2,3
)
select* ,(RollingPeopleVaccinated /Population)*100
from PopvsVac

--TEMPP TABLE
Drop table if exists #PercentPopulationVaccinated 
create table #PercentPopulationVaccinated
(continent nvarchar(255),
location nvarchar(255),
date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

 

insert into #PercentPopulationVaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths dea
join ProjectPortfolio..CovidVaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
	--where dea.continent is not null
--order by 2,3

select* ,(RollingPeopleVaccinated /Population)*100
from #PercentPopulationVaccinated


---creating view to store data for later visualizations

create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from ProjectPortfolio..CovidDeaths dea
join ProjectPortfolio..CovidVaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
	where dea.continent is not null
--order by 2,3

select*
from PercentPopulationVaccinated