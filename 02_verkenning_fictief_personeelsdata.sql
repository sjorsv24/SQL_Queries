-- Verkenning van ruwe data, fictieve personeels data van een fictieve overheidsinstelling in Databricks

-- 1.Tabel Mutaties
SELECT *
FROM raw_mutaties;

-- zijn er dubbele mutatie_ids? 

SELECT mutatie_id, COUNT(*) as aantal
FROM raw_mutaties
GROUP BY mutatie_id
HAVING aantal > 1
-- OK

-- zijn er meervoudige mutaties?

SELECT medewerker_id, ingangsdatum, mutatiesoort, COUNT(*) AS aantal
FROM raw_mutaties
GROUP BY medewerker_id, ingangsdatum, mutatiesoort
HAVING COUNT(*) > 1;

-- BEVINDING: meerdere mederwerker_id, ingangsdatum en mutatiecombinatie die 2x hetzelfde is.


-- Zijn er spaties of afwijkende hoofdletters bij mutatiesoort?
SELECT mutatiesoort, COUNT(*) AS aantal
FROM raw_mutaties
WHERE mutatiesoort IS NULL
   OR mutatiesoort != TRIM(mutatiesoort)
   OR mutatiesoort != (UPPER(SUBSTRING(mutatiesoort, 1, 1)) || LOWER(SUBSTRING(mutatiesoort, 2)))
GROUP BY mutatiesoort;
-- BEVINDING: 4x

-- eventuele andere afwijkingen in mutatiesoort
SELECT mutatiesoort, COUNT(*) AS aantal
FROM raw_mutaties
GROUP BY mutatiesoort
ORDER BY mutatiesoort;

-- BEVINDING 'omzetting vast

-- zijn er spaties of wijkende hoofdletters bij dienstverband?
SELECT dienstverband, COUNT(*) AS aantal
FROM raw_mutaties
WHERE dienstverband IS NULL
   OR dienstverband != TRIM(dienstverband)
   OR dienstverband != (UPPER(SUBSTRING(dienstverband, 1, 1)) || LOWER(SUBSTRING(dienstverband, 2)))
GROUP BY dienstverband;

-- BEVINDING 5x

SELECT dienstverband, COUNT(*) AS aantal
FROM raw_mutaties
GROUP BY dienstverband;

-- kloppen alle schalen?
SELECT r.schaal_id, s.schaal_id
FROM raw_mutaties r
LEFT JOIN raw_schalen s ON r.schaal_id = s.schaal_id
WHERE s.schaal_id IS NULL

-- BEVINDING: 2X komt er een schaal 17 voor in mutaties, maar schalen lopen t/m 16

-- kloppen alle functie_ids?

SELECT r.functie_id, f.functie_id
FROM raw_mutaties r
LEFT JOIN raw_functies f ON r.functie_id = f.functie_id
WHERE f.functie_id IS NULL;

-- BEVINDING functie_id 31 bestaat niet.

-- kloppen alle functie_ids samen met de schaal_id?

SELECT functie_id, schaal_id, COUNT(*) AS aantal
FROM raw_mutaties
GROUP BY functie_id, schaal_id
ORDER BY functie_id, schaal_id;

-- functie_id staat 1x samen met schaal_id

-- klopt ingangsdatum altijd?
SELECT MAX(ingangsdatum)
FROM raw_mutaties

-- BEVINDING: jaartaal 2027 klopt niet

-- kloppen alle fte?
SELECT mutatie_id, fte
FROM raw_mutaties
WHERE fte is NULL or fte <= 0.0 OR fte > 1.0

-- BEVINDING: een fte van 0.00 en 1.20

-- is er een medewerker die niet bestaat in de tabel mutaties?

SELECT m.medewerker_id, COUNT(*) AS aantal
FROM raw_mutaties m
LEFT JOIN raw_medewerkers w ON m.medewerker_id = w.medewerker_id
WHERE w.medewerker_id IS NULL
GROUP BY m.medewerker_id;

-- BEVINDING: komt 1x voor


-- 2. Medewerkers

-- zijn er medewerkers dubbel ingevoerd?

SELECT voornaam, achternaam, geboortedatum, COUNT(*) AS aantal
FROM raw_medewerkers
GROUP BY voornaam, achternaam, geboortedatum
HAVING COUNT(*) > 1;

-- BEVINDING 2x een duplicaat gevonden

-- zijn er null values in woonplaats? Is alles gespeld met een hoofdletter op begin? Zijn er ergens spaties?

SELECT   woonplaats, COUNT(*) AS aantal
FROM raw_medewerkers
WHERE woonplaats IS NULL OR woonplaats != TRIM(woonplaats) OR woonplaats != (UPPER(SUBSTRING(woonplaats, 1, 1) || LOWER(SUBSTRING(woonplaats, 2))))
GROUP BY woonplaats
ORDER BY aantal ASC;

-- BEVINDING: aantal steden zonder hoofdletter of met spatie

-- Zijn er null values in postcode? is alles correct gespeld? zijn er ergens spaties?

SELECT postcode, COUNT (*) AS aantal
FROM raw_medewerkers
WHERE postcode IS NULL OR postcode != TRIM(postcode) OR NOT postcode RLIKE '^[0-9]{4}[A-Z]{2}$' 
GROUP BY postcode

-- BEVINDING aantal postcodes met verkeerde spaties of geen hoofdletters.



-- 3. Formatie
SELECT *
FROM raw_formatie;

--aantal null waardes
SELECT COUNT(*)
FROM raw_formatie
WHERE jaar IS NULL OR afdeling_code IS NULL OR functie_code IS NULL OR formatie_fte IS NULL

-- zijn er dubbele rijen per jaar?
SELECT jaar, afdeling_code, functie_code, COUNT(*) AS aantal
FROM raw_formatie
GROUP BY jaar, afdeling_code,functie_code
HAVING COUNT(*) >1;

-- BEVINDING: in 2025 zijn er duplicaten van afdeling RN, RO EN KCC

-- klopt de fte altijd
SELECT MIN(formatie_fte), MAX(formatie_fte)
FROM raw_formatie;

-- BEVINDING: er is een FTE met -1.

-- hoeveel negatieve FTE's (of 0) zijn er

SELECT COUNT (*)
FROM raw_formatie
WHERE formatie_fte <= 0;

-- BEVINDING: 1 fte met negatief getal.

-- Zijn er afdeling code zonder hoofdletters, of met spaties, of uit NULL bestaan, of met een code die niet bestaat uit 2 of 3 letters?
SELECT afdeling_code, COUNT(*) as aantal
FROM raw_formatie
WHERE afdeling_code IS NULL OR afdeling_code !=UPPER(afdeling_code) OR afdeling_code != TRIM(afdeling_code)
OR LENGTH(afdeling_code) NOT BETWEEN 2 AND 3
GROUP BY afdeling_code;

-- BEVINDING 'rn' komt 4x voor zonder hoofdletter, 'KCC' moet 3x getrimd worden

-- Zijn er functie_code die niet met 'F' beginnen, of zonder hoofdletter, of uit NULL bestaan, of niet daarna uit 3 cijfers bestaan?
SELECT functie_code, COUNT(*) AS aantal
FROM raw_formatie
WHERE functie_code IS NULL OR functie_code !=UPPER(functie_code) OR functie_code != TRIM(functie_code) OR LEFT(functie_code,1) != 'F'
   OR NOT SUBSTRING(functie_code, 2) RLIKE '^[0-9]{3}$'
GROUP BY functie_code;

-- BEVINDING: f005 3x zonder hoofdletter, 'F13' 2x 
 
-- is elke afdeling er in elk jaar
SELECT UPPER(TRIM(afdeling_code)) AS afdeling, COUNT(DISTINCT jaar) AS aantal_jaren
FROM raw_formatie
GROUP BY UPPER(TRIM(afdeling_code));

-- BEVINDING RZ ontbreekt in een jaar.

SELECT UPPER(TRIM(afdeling_code)) AS afdeling, jaar
FROM raw_formatie
WHERE UPPER(TRIM(afdeling_code)) = 'RZ'
GROUP BY jaar, afdeling
ORDER BY jaar DESC;

-- BEVINDING 2027 ontbreekt
