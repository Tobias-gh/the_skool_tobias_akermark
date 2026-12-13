-- a) Antal ansökningar per utbildningsområde, flest först.
SELECT
    utbildningsområde,
    COUNT(*) AS antal_ansökningar
FROM ansökningar
GROUP BY utbildningsområde
ORDER BY antal_ansökningar DESC, utbildningsområde;

-- b) Antal beviljade ansökningar per utbildningsområde.
SELECT
    utbildningsområde,
    COUNT(*) AS antal_beviljade
FROM ansökningar
WHERE beslut = 'Beviljad'
GROUP BY utbildningsområde
ORDER BY antal_beviljade DESC, utbildningsområde;

-- c) Antal avslagna ansökningar per utbildningsområde.
SELECT
    utbildningsområde,
    COUNT(*) AS antal_avslag
FROM ansökningar
WHERE beslut = 'Avslag'
GROUP BY utbildningsområde
ORDER BY antal_avslag DESC, utbildningsområde;

-- d) Antal beviljade ansökningar per utbildningsnamn inom Data/IT.
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansökningar
WHERE utbildningsområde = 'Data/IT' AND beslut = 'Beviljad'
GROUP BY utbildningsnamn
ORDER BY antal_beviljade DESC, utbildningsnamn;

-- e) Antal avslagna ansökningar per utbildningsnamn inom Data/IT.
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_avslag
FROM ansökningar
WHERE utbildningsområde = 'Data/IT' AND beslut = 'Avslag'
GROUP BY utbildningsnamn
ORDER BY antal_avslag DESC, utbildningsnamn;

-- f) Beviljade ansökningar per administrativ enhet och utbildning inom Data/IT.
SELECT
    anordnare,
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansökningar
WHERE utbildningsområde = 'Data/IT' AND beslut = 'Beviljad'
GROUP BY anordnare, utbildningsnamn
ORDER BY antal_beviljade DESC, anordnare, utbildningsnamn;

-- g) De fem län som har flest beviljade ansökningar i Tabell 3.
-- Ansökningar markerade med 'Flera kommuner' saknar ett angivet län här.
SELECT
    län,
    COUNT(*) AS antal_beviljade
FROM ansökningar
WHERE beslut = 'Beviljad' AND län <> 'Flera kommuner'
GROUP BY län
ORDER BY antal_beviljade DESC, län
LIMIT 5;

-- h) Andel distans och bunden studieform i procent per utbildningsområde.
SELECT
    utbildningsområde,
    COUNT(*) AS totalt,
    ROUND(100.0 * COUNTIF(studieform = 'Distans') / totalt, 1) AS andel_distans,
    ROUND(100.0 * COUNTIF(studieform = 'Bunden') / totalt, 1) AS andel_bunden
FROM ansökningar
GROUP BY utbildningsområde
ORDER BY totalt DESC, utbildningsområde;

-- i) Antal utbildningar som innehåller ordet AI
SELECT
    COUNT(*) AS antal_ansökningar,
    COUNT(DISTINCT utbildningsnamn) AS antal_unika_namn
FROM ansökningar
WHERE regexp_matches(utbildningsnamn, '\bAI\b', 'i');

