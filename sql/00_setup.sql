INSTALL excel;
LOAD excel;

-- AI-generated start
CREATE OR REPLACE TABLE ansökningar AS
SELECT
    Diarienummer                                              AS diarienummer,
    Utbildningsområde                                           AS utbildningsområde,
    TRIM(Utbildningsnamn)                                       AS utbildningsnamn,
    Beslut                                                      AS beslut,
    TRIM("Utbildningsanordnare administrativ enhet")            AS anordnare,
    Huvudmannatyp                                               AS huvudmannatyp,
    Län                                                         AS län,
    Kommun                                                      AS kommun,
    "Flera kommuner"                                            AS flera_kommuner,
    Studieform                                                  AS studieform,
    Examenstyp                                                  AS examenstyp,
    TRIM("SUN5 inriktning namn")                                AS sun5_inriktning,
    "SUN5 inriktning"                                            AS sun5_kod,

    "Antal kommuner"::INTEGER                                    AS antal_kommuner,
    "YH-poäng"::INTEGER                                          AS yh_poäng,
    "Studietakt %"::INTEGER                                      AS studietakt_procent,
    "SeQF nivå"::INTEGER                                         AS seqf_nivå,
    "Sökta utbildningsomgångar"::INTEGER                         AS sökta_omgångar,
    "Beviljade utbildningsomgångar"::INTEGER                     AS beviljade_omgångar,
    "Sökta platser totalt"::INTEGER                              AS sökta_platser,
    "Beviljade platser totalt"::INTEGER                          AS beviljade_platser
-- AI-generated end

FROM read_xlsx(
    'data/resultat-ansokningsomgang-2025.xlsx',
    sheet = 'Tabell 3',
    range = 'A7:AB',
    stop_at_empty = true
);

