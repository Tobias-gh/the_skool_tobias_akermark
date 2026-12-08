
INSTALL excel;
LOAD excel;

CREATE OR REPLACE TABLE ansökningar AS
SELECT
    -- text: trim() removes stray spaces (130 cells have them)
    trim("Diarienummer")                             AS diarienummer,
    trim("Utbildningsområde")                        AS utbildningsområde,
    trim("Utbildningsnamn")                          AS utbildningsnamn,
    trim("Beslut")                                   AS beslut,          -- Beviljad / Avslag / Återkallad
    trim("Utbildningsanordnare administrativ enhet") AS anordnare,
    trim("Huvudmannatyp")                            AS huvudmannatyp,
    trim("Län")                                      AS län,
    trim("Kommun")                                   AS kommun,
    trim("Flera kommuner")                           AS flera_kommuner,  -- Ja / Nej
    trim("Studieform")                               AS studieform,      -- Bunden / Distans
    trim("Examenstyp")                               AS examenstyp,

    -- numbers
    "Antal kommuner"::INTEGER                        AS antal_kommuner,
    "YH-poäng"::INTEGER                              AS yh_poäng,
    "Studietakt %"::INTEGER                          AS studietakt_procent,
    "SeQF nivå"::INTEGER                             AS seqf_nivå,
    "Sökta utbildningsomgångar"::INTEGER             AS sökta_omgångar,
    "Beviljade utbildningsomgångar"::INTEGER         AS beviljade_omgångar,
    "Sökta platser totalt"::INTEGER                  AS sökta_platser,
    "Beviljade platser totalt"::INTEGER              AS beviljade_platser
FROM read_xlsx(
    'data/resultat-ansokningsomgang-2025.xlsx',
    sheet         = 'Tabell 3',
    range         = 'A7:AB1048576',
    ignore_errors = true           
)
WHERE "Utbildningsnamn" IS NOT NULL;
