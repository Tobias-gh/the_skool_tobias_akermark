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
    count(*) as antal_beviljade
from ansökningar
where beslut = 'Beviljad'
group by utbildningsområde
order by antal_beviljade 
desc;

--c) Antal AVSLAGNA ansökningar per utbildningsområde

--d) Antal BEVILJADE ansökningar per utbildningsnamn inom Data/IT

--e) Antal AVSLAGNA ansökningar per utbildningsnamn inom Data/IT

--f) Antal BEVILJADE ansökningar per utbildningsanordnare

--g) Topp 5 län efter antal beviljade ansökningar

--h) Andel distans och andel bundna utbildningar inom respektive utbildingsområde

--i) Antal utbildningar som innehåller ordet AI