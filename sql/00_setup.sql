
INSTALL excel;
LOAD excel;

CREATE OR REPLACE TABLE ansökningar AS
SELECT
    -- AI-generated start

    trim("Diarienummer")                             AS diarienummer,
    trim("Utbildningsområde")                        AS utbildningsområde,
    trim("Utbildningsnamn")                          AS utbildningsnamn,
    trim("Beslut")                                   AS beslut,    
    trim("Utbildningsanordnare administrativ enhet") AS anordnare,
    trim("Huvudmannatyp")                            AS huvudmannatyp,
    trim("Län")                                      AS län,
    trim("Kommun")                                   AS kommun,
    trim("Flera kommuner")                           AS flera_kommuner, 
    trim("Studieform")                               AS studieform,      
    trim("Examenstyp")                               AS examenstyp,
    trim("Utbildningsområde")                        AS utbildningsområde,
    trim("SUN5 inriktning namn")                     AS sun5_inriktning,
    trim("SUN5 inriktning")                          AS sun5_kod,

  
    "Antal kommuner"::INTEGER                        AS antal_kommuner,
    "YH-poäng"::INTEGER                              AS yh_poäng,
    "Studietakt %"::INTEGER                          AS studietakt_procent,
    "SeQF nivå"::INTEGER                             AS seqf_nivå,
    "Sökta utbildningsomgångar"::INTEGER             AS sökta_omgångar,
    "Beviljade utbildningsomgångar"::INTEGER         AS beviljade_omgångar,
    "Sökta platser totalt"::INTEGER                  AS sökta_platser,
    "Beviljade platser totalt"::INTEGER              AS beviljade_platser
    -- AI-generated end

FROM read_xlsx(
    'data/resultat-ansokningsomgang-2025.xlsx',
    sheet         = 'Tabell 3',
    range         = 'A7:AB1048576', --ai generated
    ignore_errors = true           
)
WHERE "Utbildningsnamn" IS NOT NULL;
