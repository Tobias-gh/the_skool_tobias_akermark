# The Skool – vilken YH-utbildning bör The Skool satsa på?

Labb i SQL och DuckDB. Syftet är att hjälpa utbildningsanordnaren **The Skool** att fatta datadrivna beslut om vilka YH-utbildningar de ska söka. Underlaget är Myndigheten för yrkeshögskolans (MYH) beslut för ansökningsomgången 2025: av **1 184 ansökningar beviljades 462 (39,0 %)**.

## Innehåll

| `sql/00_setup.sql` | 0 | Läser in Tabell 3 med `read_xlsx()` och skapar tabellen `ansökningar` |
| `sql/01_eda.sql` | 1 | Grundläggande EDA, frågorna a–i |
| `sql/02_data_driven.sql` | 2 | Tre egna frågor med window functions, set operations och regex |
| `03_python_och_duckdb.ipynb` | 3 (bonus) | Kombinerar Tabell 3 och 4 med Python och DuckDB |
| `data/resultat-ansokningsomgang-2025.xlsx` | – | MYH:s resultatfil |

## Kom igång

Kräver [DuckDB CLI](https://duckdb.org/docs/installation/) och [uv](https://docs.astral.sh/uv/). Kör från repots rot:

```bash
duckdb data/the_skool.duckdb < sql/00_setup.sql
duckdb data/the_skool.duckdb < sql/01_eda.sql
duckdb data/the_skool.duckdb < sql/02_data_driven.sql

uv sync    # installerar Python-paketen för notebooken
```

`00_setup.sql` döper om kolumnerna till korta svenska namn, tar bort extra mellanslag med `TRIM()` och gör om sifferkolumner till `INTEGER`. Övriga skript använder bara de nya namnen.

## Uppgift 1 – Grundläggande EDA

Flest ansökningar kom inom Ekonomi (239), Teknik och tillverkning (221) och Data/IT (220).

![Antal ansökningar per utbildningsområde](images/01_eda_a.png)

Stockholm och Västra Götaland har flest beviljade ansökningar (89 vardera). 48 ansökningar har ordet *AI* i namnet, fördelat på 37 unika utbildningsnamn.

![Topp 5 län och AI-utbildningar](images/01_eda_g_i.png)

## Uppgift 2 – Datadrivna beslut

Frågorna går från brett till smalt: först vilket område, sedan vilka grupper och yrkesroller inom området, och sist enskilda inriktningar.

### a) Window functions – vilket område är mest lovande?

Varje område med minst 20 ansökningar rangordnas med `RANK()` på två mått: antal beviljade och beviljandegrad. **Teknik och tillverkning** får slutplacering 1, med flest beviljade (117) och näst högst beviljandegrad (52,9 %). Ekonomi har näst flest beviljade men hamnar 5:a, eftersom bara 36,0 % beviljas. Data/IT har lägst beviljandegrad (14,1 %).

![Window functions](images/02a_window_functions.png)

### b) Set operations – var avgör ansökans kvalitet?

`INTERSECT` hittar SUN5-inriktningar inom Teknik och tillverkning som fått både beviljade och avslagna ansökningar. Där finns ett behov, men alla som söker får inte ja. **Underhållstekniker** sticker ut med 9 av 12 beviljade (75,0 %). Lägst ligger Processtekniker (18,2 %).

![Set operations](images/02b_set_operations.png)

### c) Regex – vilka grupper och yrkesroller lyckas bäst?

`regexp_extract()` plockar ut de tre första siffrorna i SUN5-koden, som anger en större grupp. `regexp_matches()` hittar yrkesrollen i utbildningsnamnet. **Elektronik och automation** (59,5 %) och **Energi och el** (55,4 %) är stora grupper med hög beviljandegrad. Tekniker och ingenjör ligger lika (~55 %), medan ingen av de 9 ansökningarna för operatör/elektriker beviljades.

![Regex](images/02c_regex.png)

## Uppgift 3 – Bonus: flera kommuner

I Tabell 3 står *Flera kommuner* för ansökningar som ska bedrivas på flera orter. Notebooken kör `00_setup.sql` i en databas i minnet, läser in Tabell 4 och kopplar ihop tabellerna på diarienumret med `LEFT JOIN`. Då får varje ansökan beslut, län och kommun för varje ort.

- **295 ansökningar** omfattar flera kommuner.
- Alla fick **samma beslut i varje kommun**. MYH beslutar om ansökan som helhet, inte per ort.
- **YH Akademin AB** har beviljade ansökningar i flest kommuner (20) och sökte i totalt 38.

![Bonus](images/03_bonus.png)

## Rekommendation till The Skool

Satsa på **Teknik och tillverkning**, med fokus på underhåll, elektronik och automation samt energi och el. Undvik Data/IT och AI-utbildningar just nu, eftersom MYH beviljar mycket få av dem.

## Begränsningar

- Analysen bygger på en enda ansökningsomgång (2025).
- Små grupper ger osäkra procentsatser. Därför används minimigränser i flera frågor.
- Yrkesrollerna är grupperade med egna regexmönster.
- Ett beviljande visar inte om utbildningen faktiskt startade.
