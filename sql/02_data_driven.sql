-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- a) WINDOW FUNCTIONS
-- Fråga: Vilket utbildningsområde är mest lovande för The Skool?
--
-- Varför: MYH beviljar bara utbildningar som arbetsmarknaden behöver.
--         Många beviljade ansökningar visar vad staten anser behövs i arbetsmarknaden och en
--         hög beviljandegrad visar var en ansökan har goda chanser.
--
-- Hur: Varje område rangordnas efter två mått med RANK():
--      - placering_antal_beviljade  => hur MÅNGA ansökningar som beviljades
--      - placering_beviljandegrad    => hur STOR andel som beviljades
--      summa_placeringar lägger ihop de två, och slutplacering
--      rangordnar områdena på summan (lägst = bäst).
--      Områden med färre än 20 ansökningar räknas inte med.
--
-- Resultat:
--      Teknik och tillverkning med (1:a på antal
--           beviljade, 2:a på beviljandegrad med 52,9 %).

--      Ekonomi har näst flest beviljade men hamnar 5:a, eftersom
--           bara 36,0 % beviljas.
--
--      Data/IT har lägst beviljandegrad (14,1 %).
--
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
WITH per_område AS (
    SELECT
        utbildningsområde,
        COUNT(*)                                    AS antal_ansökningar,
        COUNT(*) FILTER (WHERE beslut = 'Beviljad') AS antal_beviljade
    FROM ansökningar
    GROUP BY utbildningsområde
),
med_mått AS (
    SELECT
        *,
        antal_beviljade * 100.0 / antal_ansökningar             AS beviljandegrad,
        antal_beviljade * 100.0 / SUM(antal_beviljade) OVER ()  AS andel_beviljade
    FROM per_område
),
med_placering AS (
    SELECT
        *,
        RANK() OVER (ORDER BY antal_beviljade DESC)        AS placering_antal_beviljade,
        RANK() OVER (ORDER BY beviljandegrad DESC)         AS placering_beviljandegrad
    FROM med_mått
    WHERE antal_ansökningar >= 20
)
SELECT
    utbildningsområde,
    antal_ansökningar,
    antal_beviljade,
    ROUND(beviljandegrad, 1)                               AS beviljandegrad_procent,
    ROUND(andel_beviljade, 1)                              AS andel_beviljade_procent,
    placering_antal_beviljade,
    placering_beviljandegrad,
    placering_antal_beviljade + placering_beviljandegrad   AS summa_placeringar,
    RANK() OVER (ORDER BY placering_antal_beviljade + placering_beviljandegrad,
                          placering_antal_beviljade)       AS slutplacering
FROM med_placering
ORDER BY slutplacering;

-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- b) SET OPERATIONS
-- Fråga: Inom Teknik och tillverkning, vilka inriktningar har störst chans att bli beviljade?
--
-- Varför: Ett beviljande visar att MYH ser ett behov av utbildningen.
--         Men när samma inriktning får avslag hos andra anordnare är
--         det ansökans kvalitet som avgör. Här kan The Skool bli beviljad
--         om ansökan är starkare än konkurrenternas.
--
-- Hur: Inriktning hämtas från SUN5, MYH:s standardiserade indelning.
--      INTERSECT behåller bara de inriktningar som finns både bland de
--      beviljade och bland de avslagna. Resultatet kopplas sedan
--      tillbaka till ansökningar med JOIN för att räkna beviljandegraden
--      per inriktning. Högst beviljandegrad visas först.
--
-- Resultat: Totalt 25 inriktningar. 
--      Underhållstekniker sticker ut med både hög
--           beviljandegrad och många ansökningar (75,0 %, 9 av 12).
--      järnvägstekniker/eltekniker har också beviljandegrad på 75 % men bara totalt 7 ansökningar.
--      Utbildningen med den sämta beviljandegrad är Processtekniker (18,2 %, 2 av 11).
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
WITH både_och AS (
    SELECT sun5_inriktning
    FROM ansökningar
    WHERE utbildningsområde = 'Teknik och tillverkning'
      AND beslut = 'Beviljad'

    INTERSECT

    SELECT sun5_inriktning
    FROM ansökningar
    WHERE utbildningsområde = 'Teknik och tillverkning'
      AND beslut = 'Avslag'
)
SELECT
    b.sun5_inriktning,
    COUNT(*)                                      AS antal_ansökningar,
    COUNT(*) FILTER (WHERE a.beslut = 'Beviljad') AS antal_beviljade,
    ROUND(COUNT(*) FILTER (WHERE a.beslut = 'Beviljad') * 100.0
          / COUNT(*), 1)                          AS beviljandegrad_procent
FROM både_och AS b
JOIN ansökningar AS a
  ON a.sun5_inriktning = b.sun5_inriktning
 AND a.utbildningsområde = 'Teknik och tillverkning'
GROUP BY b.sun5_inriktning
ORDER BY beviljandegrad_procent DESC, antal_ansökningar DESC, b.sun5_inriktning;


-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------
-- c) REGEX FUNCTIONS
-- Fråga: Inom Teknik och tillverkning, vilken sun5_grupp av utbildningar och
--        vilken yrkesroll har störst chans att bli beviljad?
--
-- Varför: För att välja vilken utbildning de ska starta behöver The Skool
--         först en överblick. De tre första siffrorna i SUN5-koden samlar
--         närliggande inriktningar i större grupper, t.ex. 522 = energi
--         och el, och visar vilka grupper som har bäst chans.
--
-- Hur: regexp_extract() plockar ut de tre första siffrorna ur SUN5-koden.
--      regexp_matches() letar efter rollord som "tekniker" eller
--      "ingenjör" i utbildningsnamnet. Båda sparas i en tillfällig
--      tabell, och sedan räknas beviljandegraden ut per sun5_grupp och
--      per yrkesroll.
--
-- Resultat: Trä, plast och material har högst beviljandegrad (88,9 %),
--           men bara 9 ansökningar. Bland de stora grupperna ligger
--           Elektronik och automation (59,5 %) och Energi och el (55,4 %)
--           högst, och Kemi och process lägst (26,7 %).
--           Tekniker och Ingenjör ligger lika (~55 %),
--           Operatör/elektriker fick 0 av 9 beviljade.
-- ------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------

CREATE OR REPLACE TEMP TABLE teknik_taggade AS
SELECT
    utbildningsnamn,
    beslut,
    sun5_kod,
    regexp_extract(sun5_kod, '^(\d{3})', 1)                AS sun5_grupp,
    -- AI-generated start
    CASE
        WHEN regexp_matches(utbildningsnamn, 'ingenjör|engineer', 'i')                                    THEN 'Ingenjör'
        WHEN regexp_matches(utbildningsnamn, 'tekniker|technician', 'i')                                  THEN 'Tekniker'
        WHEN regexp_matches(utbildningsnamn, 'konstruktör|designer', 'i')                                 THEN 'Konstruktör / designer'
        WHEN regexp_matches(utbildningsnamn, 'projektledare|manager|planerare|samordnare|ansvarig', 'i')   THEN 'Ledare / planerare'
        WHEN regexp_matches(utbildningsnamn, 'specialist', 'i')                                           THEN 'Specialist'
        WHEN regexp_matches(utbildningsnamn, 'operatör|elektriker|installatör', 'i')                      THEN 'Operatör / elektriker'
        ELSE 'Övrigt'
    END AS yrkesroll
    -- AI-generated end
FROM ansökningar
WHERE utbildningsområde = 'Teknik och tillverkning';


SELECT
    sun5_grupp,
    CASE sun5_grupp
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
    END                                           AS gruppnamn,
    COUNT(DISTINCT sun5_kod)                      AS antal_inriktningar,
    COUNT(*)                                      AS antal_ansökningar,
    COUNT(*) FILTER (WHERE beslut = 'Beviljad')   AS antal_beviljade,
    ROUND(COUNT(*) FILTER (WHERE beslut = 'Beviljad') * 100.0
          / COUNT(*), 1)                          AS beviljandegrad_procent
FROM teknik_taggade
GROUP BY sun5_grupp
HAVING COUNT(*) >= 5          -
ORDER BY beviljandegrad_procent DESC;


SELECT
    yrkesroll,
    COUNT(*)                                      AS antal_ansökningar,
    COUNT(*) FILTER (WHERE beslut = 'Beviljad')   AS antal_beviljade,
    ROUND(COUNT(*) FILTER (WHERE beslut = 'Beviljad') * 100.0
          / COUNT(*), 1)                          AS beviljandegrad_procent
FROM teknik_taggade
GROUP BY yrkesroll
ORDER BY beviljandegrad_procent DESC;

