--a) Antal ansökningar per utbildningsområde, sorterat på flest ansökningar
select
    utbildningsområde,
    COUNT(*) AS antal_ansökningar
from ansökningar
group by utbildningsområde
order by antal_ansökningar 
desc;

--b) Antal BEVILJADE ansökningar per utbildningsområde
select 
    utbildningsområde,
    COUNT(*) as antal_beviljade
from ansökningar
where beslut = 'Beviljad'
group by utbildningsområde
order by antal_beviljade 
desc;

--c) Antal AVSLAGNA ansökningar per utbildningsområde
select
    utbildningsområde,
    COUNT(*) as antal_avslag
from ansökningar
where beslut = 'Avslag'
group by utbildningsområde
order by antal_avslag
desc;

--d) Antal BEVILJADE ansökningar per utbildningsnamn inom Data/IT

select
    utbildningsnamn,
    count(*) as antal_beviljade
from ansökningar
where beslut = 'Beviljad'
    and utbildningsområde = 'Data/IT'
group by utbildningsnamn
order by antal_beviljade desc, utbildningsnamn;

--e) Antal AVSLAGNA ansökningar per utbildningsnamn inom Data/IT
select
    utbildningsnamn,
    count(*) as antal_avslag
from ansökningar
where beslut = 'Avslag'
    and utbildningsområde = 'Data/IT'
group by utbildningsnamn
order by antal_avslag desc, utbildningsnamn;

--f) Antal BEVILJADE ansökningar per utbildningsanordnare administrativ enhet & utbildningsnamn, inom Data/IT
select
    anordnare,
    utbildningsnamn,
    count(*) as antal_beviljade
from ansökningar
where beslut = 'Beviljad'
    and utbildningsområde = 'Data/IT'
group by anordnare, utbildningsnamn
order by antal_beviljade desc, anordnare, utbildningsnamn;

--g) Topp 5 län efter antal beviljade ansökningar
select
    län,
    count(*) as antal_beviljade
from ansökningar
where beslut = 'Beviljad'
    and län not ILIKE 'flera kommuner'
group by län
order by antal_beviljade desc
limit 5;

--h) Andel distans och andel bundna utbildningar inom respektive utbildningsområde
SELECT
    utbildningsomrade,
    COUNT(*) AS totalt,
    ROUND(COUNT(*) FILTER (WHERE studieform ILIKE 'distans') * 100.0 / COUNT(*), 1) AS andel_distans,
    ROUND(COUNT(*) FILTER (WHERE studieform ILIKE 'bunden')  * 100.0 / COUNT(*), 1) AS andel_bunden
FROM ansokningar
GROUP BY utbildningsomrade
ORDER BY totalt DESC;


--i) Antal utbildningar som innehåller ordet AI
select
    count(*) as antal_AI_utbildningar
from ansökningar
where regexp_matches(utbildningsnamn, '\bAI\b');
