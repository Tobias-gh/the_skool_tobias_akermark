-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- a) WINDOW FUNCTIONS
--
-- Fråga
-- Vilket utbildningsområde kombinerade många beviljade ansökningar
-- med hög beviljandegrad 2025?
--
-- Varför
-- The Skool vill välja ett område att undersöka närmare. Ett område
-- kan ha många beviljade ansökningar för att många sökte. Därför är
-- det också intressant att se hur stor andel som beviljades.
--
-- Hur
-- RANK() ger varje område med minst 20 ansökningar två placeringar.
--   - placering_antal_beviljade bygger på antalet beviljade ansökningar.
--   - placering_beviljandegrad bygger på andelen som beviljades i området.
-- Lägst summa vinner. Vid lika summa går flest beviljade först.
-- Andelen av alla beviljade beräknas separat och omfattar även små områden.
--
-- Resultat
-- Teknik och tillverkning kom först. Området hade flest beviljade
-- ansökningar (117 av 221) och näst högst beviljandegrad (52,9 %).
-- Ekonomi, administration och försäljning hade näst flest beviljade
-- men hamnade på femte plats med en beviljandegrad på 36,0 %.
-- Data/IT hade lägst beviljandegrad bland de jämförda områdena (14,1 %).
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------

WITH per_område AS (
    SELECT
        utbildningsområde,
        COUNT(*) AS antal_ansökningar,
        COUNTIF(beslut = 'Beviljad') AS antal_beviljade,
        100.0 * antal_beviljade / antal_ansökningar AS beviljandegrad,
        100.0 * antal_beviljade / SUM(antal_beviljade) OVER () AS andel_beviljade
    FROM ansökningar
    GROUP BY utbildningsområde
),
placeringar AS (
    SELECT
        *,
        RANK() OVER (ORDER BY antal_beviljade DESC) AS placering_antal_beviljade,
        RANK() OVER (ORDER BY beviljandegrad DESC) AS placering_beviljandegrad
    FROM per_område
    WHERE antal_ansökningar >= 20
)
SELECT
    utbildningsområde,
    antal_ansökningar,
    antal_beviljade,
    ROUND(beviljandegrad, 1) AS beviljandegrad_procent,
    ROUND(andel_beviljade, 1) AS andel_beviljade_procent,
    placering_antal_beviljade,
    placering_beviljandegrad,
    placering_antal_beviljade + placering_beviljandegrad AS summa_placeringar,
    RANK() OVER (ORDER BY summa_placeringar, placering_antal_beviljade) AS slutplacering
FROM placeringar
ORDER BY slutplacering;

-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- b) SET OPERATIONS
--
-- Fråga
-- Vilka inriktningar inom Teknik och tillverkning fick både beviljade
-- och avslagna ansökningar, och hur stor andel beviljades?
--
-- Varför
-- The Skool kan jämföra inriktningar där besluten varierade. Antalet
-- ansökningar visar hur stort underlag varje procentsats bygger på.
--
-- Hur
-- Den tillfälliga vyn teknik används i både b och c. INTERSECT hittar
-- de SUN5-inriktningar som finns bland både beviljade och avslagna
-- ansökningar. JOIN kopplar inriktningarna till ansökningarna så att
-- vi kan räkna ut beviljandegraden för varje inriktning.
--
-- Resultat
-- Av 25 inriktningar med båda utfallen delade två på förstaplatsen.
-- För underhållstekniker beviljades 9 av 12 ansökningar och för
-- järnvägstekniker/eltekniker 3 av 4. Båda fick alltså 75,0 %.
-- Processtekniker hade lägst beviljandegrad med 2 av 11 (18,2 %).
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------

CREATE OR REPLACE TEMP VIEW teknik AS
SELECT sun5_inriktning, sun5_kod, utbildningsnamn, beslut
FROM ansökningar
WHERE utbildningsområde = 'Teknik och tillverkning';

WITH blandade_beslut AS (
    SELECT sun5_inriktning FROM teknik WHERE beslut = 'Beviljad'
    INTERSECT
    SELECT sun5_inriktning FROM teknik WHERE beslut = 'Avslag'
)
SELECT
    sun5_inriktning,
    COUNT(*) AS antal_ansökningar,
    COUNTIF(beslut = 'Beviljad') AS antal_beviljade,
    ROUND(100.0 * antal_beviljade / antal_ansökningar, 1) AS beviljandegrad_procent
FROM teknik
JOIN blandade_beslut USING (sun5_inriktning)
GROUP BY sun5_inriktning
ORDER BY beviljandegrad_procent DESC, antal_ansökningar DESC, sun5_inriktning;

-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- c) REGEX FUNCTIONS
--
-- Fråga
-- Hur varierade beviljandegraden mellan SUN-grupper och yrkesroller
-- inom Teknik och tillverkning?
--
-- Varför
-- The Skool kan använda jämförelsen för att välja vilka teknikområden
-- och yrkesroller som är värda att diskutera med arbetsgivare.
--
-- Hur
-- regexp_extract() hämtar de tre första siffrorna i SUN5-koden.
-- Den första frågan visar SUN-grupper med minst fem ansökningar.
-- I den andra frågan söker regexp_matches() efter ord som "tekniker"
-- och "ingenjör" i utbildningsnamnet. Första träffen i CASE avgör rollen.
--
-- Resultat
-- Trä, plast och material hade högst beviljandegrad (88,9 %, 8 av 9).
-- Elektronik och automation låg på 59,5 % och Energi och el på 55,4 %.
-- Bland yrkesrollerna låg specialist högst med 4 av 5 beviljade (80,0 %).
-- Underlaget var större för tekniker (57 av 102) och ingenjörer (23 av 42).
-- Ingen av de 9 ansökningarna i gruppen operatör/elektriker beviljades.
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------

-- Beviljandegrad per SUN-grupp
SELECT
    regexp_extract(sun5_kod, '^\d{3}') AS sun5_grupp,
    CASE sun5_grupp
     -- AI-generated start
        WHEN '521' THEN 'Maskin- och verkstadsteknik'
        WHEN '522' THEN 'Energi och el'
        WHEN '523' THEN 'Elektronik och automation'
        WHEN '524' THEN 'Kemi och process'
        WHEN '525' THEN 'Fordon och farkoster'
        WHEN '526' THEN 'Industriell ekonomi'
        WHEN '527' THEN 'Miljöteknik'
        WHEN '541' THEN 'Livsmedel'
        WHEN '542' THEN 'Textil och konfektion'
        WHEN '543' THEN 'Trä, plast och material'
        WHEN '544' THEN 'Gruvteknik'
        -- AI-generated end
    END AS gruppnamn,
    COUNT(DISTINCT sun5_kod) AS antal_inriktningar,
    COUNT(*) AS antal_ansökningar,
    COUNTIF(beslut = 'Beviljad') AS antal_beviljade,
    ROUND(100.0 * antal_beviljade / antal_ansökningar, 1) AS beviljandegrad_procent
FROM teknik
GROUP BY sun5_grupp
HAVING antal_ansökningar >= 5
ORDER BY beviljandegrad_procent DESC, antal_ansökningar DESC;

SELECT
    -- AI-generated start
    CASE
        WHEN regexp_matches(utbildningsnamn, 'ingenjör|engineer', 'i') THEN 'Ingenjör'
        WHEN regexp_matches(utbildningsnamn, 'tekniker|technician', 'i') THEN 'Tekniker'
        WHEN regexp_matches(utbildningsnamn, 'konstruktör|designer', 'i') THEN 'Konstruktör / designer'
        WHEN regexp_matches(utbildningsnamn, 'projektledare|manager|planerare|samordnare|ansvarig', 'i')
            THEN 'Ledare / planerare'
        WHEN regexp_matches(utbildningsnamn, 'specialist', 'i') THEN 'Specialist'
        WHEN regexp_matches(utbildningsnamn, 'operatör|elektriker|installatör', 'i') THEN 'Operatör / elektriker'
        ELSE 'Övrigt'
    END AS yrkesroll,
    -- AI-generated end
    COUNT(*) AS antal_ansökningar,
    COUNTIF(beslut = 'Beviljad') AS antal_beviljade,
    ROUND(100.0 * antal_beviljade / antal_ansökningar, 1) AS beviljandegrad_procent
FROM teknik
GROUP BY yrkesroll
ORDER BY beviljandegrad_procent DESC, antal_ansökningar DESC;
