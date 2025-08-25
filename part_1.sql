--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT COUNT(*), count(DISTINCT companyDomain) FROM si_dataops_prod.daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml LIMIT 1000 ;  
 
--
-----------------------------------------------------------------------------------------------------------------------------
 
--
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- 
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--

ALTER TABLE daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml ADD COLUMN cleaned_domain STRING ;

--
-----------------------------------------------------------------------------------------------------------------------------
--


SELECT DISTINCT companyDomain, TRIM('.,:' FROM NULLIF(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(LOWER(TRIM(NULLIF(companyDomain, '\\N'))),'^(https?://)?((www([0-9]+)?\\.)|(ww([0-9]+)?\\.))?',''),'(/|\\?)\\n?(.+)?','')),''))
FROM daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml
WHERE companyDomain <> TRIM('.,:' FROM NULLIF(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(LOWER(TRIM(NULLIF(companyDomain, '\\N'))),'^(https?://)?((www([0-9]+)?\\.)|(ww([0-9]+)?\\.))?',''),'(/|\\?)\\n?(.+)?','')),''))
LIMIT 1000 
;  

--
-----------------------------------------------------------------------------------------------------------------------------
--

UPDATE daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml
SET cleaned_domain = TRIM('.,:' FROM NULLIF(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(LOWER(TRIM(NULLIF(companyDomain, '\\N'))),'^(https?://)?((www([0-9]+)?\\.)|(ww([0-9]+)?\\.))?',''),'(/|\\?)\\n?(.+)?','')),''))
WHERE cleaned_domain IS NULL  
AND NULLIF(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(LOWER(TRIM(NULLIF(companyDomain, '\\N'))),'^(https?://)?((www([0-9]+)?\\.)|(ww([0-9]+)?\\.))?',''),'(/|\\?)\\n?(.+)?','')),'') IS NOT NULL
; 

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT DISTINCT companyName ,companyDomain,  cleaned_domain --, cleaned_domain , Flag 
FROM si_dataops_prod.daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml
--WHERE cleaned_domain ILIKE '%@%' 									--in case there is an email addressin the domain column
--WHERE REGEXP_LIKE(cleaned_domain, '[^A-Za-z0-9\\.\\-]')			--this is to check any special or no accepatable charachet in email
--WHERE cleaned_domain NOT ILIKE '%.%'				--to check domain without a dot [.] in it
--WHERE cleaned_domain ILIKE '%..%'		  							--to check domain which has two consecutive dots [..] in it
--WHERE cleaned_domain ILIKE 'http%'--0									--to check the domain which starts with http, ideally "https://www.astegic.com/anything-else" --> should be converted to "astegic.com"
--WHERE cleaned_domain ILIKE 'ww%'--0	 						--same as above except these are starting with www
--WHERE NOT REGEXP_LIKE(('Vivek@'||cleaned_domain), '^(\\(.*\\))?([\\w!#$%&''*+\\-/=?^\\_`\\{\\|\\}~;]+)((\\.[\\w!#$%&''*+\\-/=?^\\_`\\{\\|\\}~]*)+)?(\\(.*\\))?@(\\(.*\\))?([\\w\\[\\.\\-:])+(\\.([\\w\\-:])+)[\\w\\[](\\(.*\\))?$')
								--the above syntax is to check if an email has a valid syntax. an email can be read as "local-part@domain" similar method we're using in above statement to check if the domain will make a valid email syntax if local-part is concatenated with it 
LIMIT 1000  
; 

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT DISTINCT companyName ,companyDomain,  cleaned_domain  
FROM si_dataops_prod.daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml 
--WHERE cleaned_domain = 'bitly.com'
--WHERE cleaned_domain = 'bit.ly' 
--WHERE cleaned_domain = 'facebook.com' 
--WHERE cleaned_domain = 'linktr.ee'  
--WHERE cleaned_domain = 'fb.com'
--WHERE cleaned_domain = 'goo.gl'
--WHERE cleaned_domain = 'goo.gle'
--WHERE cleaned_domain = 'buf.ly'
--WHERE cleaned_domain = 'google.com'
--WHERE cleaned_domain ILIKE  '%google%' 
--WHERE cleaned_domain = 'twitter.com'
--WHERE cleaned_domain = 'yahoo.com'
--WHERE cleaned_domain = 'instagram.com'
--WHERE cleaned_domain = 'en.wekipedia.com'
--WHERE cleaned_domain = 'wekipedia.org'
--WHERE cleaned_domain = 'en.wikipedia.com' 
--WHERE cleaned_domain = 'wikipedia.org'
--WHERE cleaned_domain ILIKE '%lnkd.in%'
--WHERE cleaned_domain ILIKE '%linkedin%' 
--WHERE cleaned_domain ILIKE '%link.in%'
--WHERE cleaned_domain ILIKE '%likd.in%'
--WHERE cleaned_domain ILIKE '%buff.ly%'
--WHERE cleaned_domain = 'onlinecareer360.com' 
--WHERE cleaned_domain = 'cvs.co'
--WHERE cleaned_domain = 'aol.com' 
--WHERE cleaned_domain = 'gmail.com' 
--WHERE cleaned_domain IN (SELECT DISTINCT email_domain FROM daas.Standard_Personal_Email_Domains) 
--WHERE companyName ILIKE '%Retired%' AND cleaned_domain IS NOT NULL 
--WHERE companyName ILIKE '%Re-tired%' AND cleaned_domain IS NOT NULL 
--WHERE companyName ILIKE '%self%emplocleaned_domain ILIKE 'ww%'%' AND cleaned_domain IS NOT NULL 
--WHERE REGEXP_LIKE(companyName, '(^|[\W])None($|[\W])') AND cleaned_domain IS NOT NULL AND daas.ISUTF8(companyName) IS TRUE
--WHERE companyName ILIKE '%None%' AND cleaned_domain IS NOT NULL 
--WHERE REGEXP_LIKE(companyName, '(^|[\\W])N.?a($|[\\W])') AND cleaned_domain IS NOT NULL
--WHERE companyName IN ('N A', 'N A Limited', 'N/A''') AND cleaned_domain IS NOT NULL
--WHERE companyName ILIKE '%Freelancer%' AND cleaned_domain IS NOT NULL
--WHERE companyName ILIKE '%disclose%' AND cleaned_domain IS NOT NULL
--WHERE companyName ILIKE '%Not Available%' AND cleaned_domain IS NOT NULL
--WHERE companyName ILIKE '%self%' AND cleaned_domain IS NOT NULL 
--WHERE companyName ILIKE '%Consultant%' AND cleaned_domain IS NOT NULL 
--WHERE REGEXP_LIKE(companyName, '(?i)(^|[\W])Owner($|[\W])') AND cleaned_domain IS NOT NULL AND daas.ISUTF8(companyName) IS TRUE
--WHERE companyName ILIKE '%Not%Working%' AND cleaned_domain IS NOT NULL
--WHERE cleaned_domain ILIKE '%wixsite%'
--WHERE cleaned_domain = 'wixsite.com'  
--WHERE cleaned_domain = 'apps.apple.com'
--WHERE cleaned_domain ILIKE '%apple%'
--WHERE cleaned_domain = 'github.com'
--WHERE cleaned_domain = 'yelp.com'
--WHERE cleaned_domain ILIKE '%shopify%'
--WHERE cleaned_domain = 'yourstory.com'
--WHERE cleaned_domain = 't.co'
--WHERE cleaned_domain = 't.me'
--WHERE cleaned_domain ILIKE '%google%'
--WHERE cleaned_domain = 'itunes.apple.com'
--WHERE cleaned_domain = 'angel.co'
--WHERE cleaned_domain ILIKE '%tiktok%'
--WHERE cleaned_domain = 'heylink.me'
--WHERE NULLIF(REGEXP_REPLACE(cleaned_domain, '[0-9\\.]', ''),'') IS NULL AND NULLIF(cleaned_domain, '') IS NOT NULL
ORDER BY 1 
; 

--
-----------------------------------------------------------------------------------------------------------------------------
--

--Create TABLE daas.dax_10111_domains_with_subdomains_ml_20250306_20250306 as 
SELECT DISTINCT cleaned_domain AS domain 
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(cleaned_domain)), '/.+', ''), '\\.[^.]+\\.[a-z]+$')) AS subdomain1
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(cleaned_domain)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain2
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(cleaned_domain)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain3
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(cleaned_domain)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain4
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(cleaned_domain)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain5
FROM daas.DAX_10111_VisitorIntel_Unmatched_20250306_ml
WHERE cleaned_domain IS NOT NULL  
LIMIT 100
;

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT `domain`,  LENGTH(`domain`)- LENGTH(REGEXP_REPLACE(`domain`,'\\.','')) AS LENGTH from daas.dax_10111_domains_with_subdomains_ml_20250306 ORDER BY  LENGTH(`domain`)- LENGTH(REGEXP_REPLACE(`domain`,'\\.','')) DESC 
; 

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT DISTINCT
	 CASE WHEN subdomain1 IS NOT NULL THEN subdomain1 ELSE dws.`domain` END AS `domain` , NULL::STRING AS companyName,NULL::STRING AS liURL,NULL::STRING AS email
FROM daas.dax_10111_domains_with_subdomains_ml_20250306 dws
LEFT JOIN daas.o_cds_domains_snapshot_ao cds ON dws.`domain` = cds.`domain`
LEFT JOIN daas.o_cds_domains_snapshot_ao cds1 ON dws.subdomain1 = cds1.`domain`
LEFT JOIN daas.o_cds_domains_snapshot_ao cds2 ON dws.subdomain2 = cds2.`domain`
LEFT JOIN daas.o_cds_domains_snapshot_ao cds3 ON dws.subdomain3 = cds3.`domain`
LEFT JOIN daas.o_cds_domains_snapshot_ao cds4 ON dws.subdomain4 = cds4.`domain`
LEFT JOIN daas.o_cds_domains_snapshot_ao cds5 ON dws.subdomain5 = cds5.`domain`
WHERE cds.`domain` IS NOT NULL
--AND cds1.`domain` IS NULL 
--AND cds2.`domain` IS NULL
--AND cds3.`domain` IS NULL  
--AND cds4.`domain` IS NULL
--AND cds5.`domain` IS NULL
;  

--
-----------------------------------------------------------------------------------------------------------------------------
-- Data that needs to be deliver to gary ( after this data delivery gary will send us DV results file )
-- This is the the part-1

SELECT DISTINCT 
	 CASE WHEN FROM daas.dax_10111_domains_with_subdomains_ml_20250306 IS NOT NULL THEN subdomain1 ELSE dws.domain END AS `domain` , cds.*--,  NULL::STRING AS companyName,NULL::STRING AS liURL,NULL::STRING AS email
FROM daas.dax_10111_domains_with_subdomains_ml_20250306 dws 
LEFT JOIN daas.o_cds_domains_snapshot_ao cds ON dws.domain = cds.`domain`
--LEFT JOIN daas.o_cds_domains_snapshot_ao cds1 ON dws.subdomain1 = cds1.`domain`
--LEFT JOIN daas.o_cds_domains_snapshot_ao cds2 ON dws.subdomain2 = cds2.`domain`
--LEFT JOIN daas.o_cds_domains_snapshot_ao cds3 ON dws.subdomain3 = cds3.`domain`
--LEFT JOIN daas.o_cds_domains_snapshot_ao cds4 ON dws.subdomain4 = cds4.`domain`
--LEFT JOIN daas.o_cds_domains_snapshot_ao cds5 ON dws.subdomain5 = cds5.`domain`
WHERE cds.`domain` IS NULL
WHERE cds1.`domain` IS NULL 
AND cds2.`domain` IS NULL
AND cds3.`domain` IS NULL  
AND cds4.`domain` IS NULL
AND cds5.`domain` IS NULL
;


