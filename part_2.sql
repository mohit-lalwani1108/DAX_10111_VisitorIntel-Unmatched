-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------
-- Part-2 Deliver ( This process we continue once gary send us the domain DV results )
-----------------------------------------------------------------------------------------------------------------------------
--

--CREATE TABLE daas.dax_10111_domains_with_subdomains_valid_invalid_ml as
SELECT DISTINCT DOMAIN AS domain , DOMAIN_STATUS 
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[a-z]+$')) AS subdomain1
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain2
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain3
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain4
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain5
FROM daas.domain_validation_20250409_ml
WHERE DOMAIN IS NOT NULL AND DOMAIN_STATUS IN ('valid', 'invalid'/*, 'redirected'*/)
;

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT * from si_dataops_prod.daas.dax_10111_domains_with_subdomains_valid_invalid_ml limit 100 ;

--
-----------------------------------------------------------------------------------------------------------------------------
--

SELECT * from daas.domain_validation_20250409_ml WHERE DOMAIN_STATUS = 'invalid' ;

--
-----------------------------------------------------------------------------------------------------------------------------
-- Data for to be delivered for valid status
-- Valid ( File 1 )

--CREATE TABLE daas.DAX_10111_VisitorIntel_Unmatched_Valid_20250409_ml as 
SELECT * FROM
(
	SELECT DISTINCT
		 CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END AS `domain`
		,CASE WHEN lcr.country_code IS NULL OR lcr.country_code IN ('TV', 'AI', 'IO') THEN 'US' WHEN lcr.country_code = 'EU' THEN 'DE' ELSE lcr.country_code END AS countryCode
		,INITCAP(REGEXP_REPLACE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END, '\\..+$', '')) AS name
		,CASE WHEN vws.DOMAIN_STATUS IN ('valid') THEN 'active' WHEN vws.DOMAIN_STATUS IN ('invalid') THEN 'inactive' END AS status 
	FROM daas.dax_10111_domains_with_subdomains_valid_invalid_ml vws
	LEFT JOIN si_dataops_prod.daas.net_new_companies_blacklist_keywords_ao
	 bk ON REGEXP_LIKE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END, bk.term)
	LEFT JOIN si_dataops_prod.daas.lookup_country_region lcr ON UPPER(TRIM('.' FROM REGEXP_SUBSTR(vws.DOMAIN, '\\.[a-z]+$'))) = lcr.country_code
	LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON vws.DOMAIN = cds.`domain`
	LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds1 ON vws.DOMAIN = cds1.`domain`
	WHERE cds.`domain` IS NULL
	AND cds1.`domain` IS NULL  
	AND bk.term IS NULL   
) AS SUBQUERRY WHERE status IN ('active') 
;  

--
-----------------------------------------------------------------------------------------------------------------------------
-- Data for to be delivered for Invalid status
-- invalid ( File 2 )

CREATE TABLE daas.DAX_10111_VisitorIntel_Unmatched_inValid_20250409_ml as  
SELECT * FROM 
(
	SELECT DISTINCT
		 CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END AS `domain`
		,CASE WHEN lcr.country_code IS NULL OR lcr.country_code IN ('TV', 'AI', 'IO') THEN 'US' WHEN lcr.country_code = 'EU' THEN 'DE' ELSE lcr.country_code END AS countryCode
		,INITCAP(REGEXP_REPLACE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END, '\\..+$', '')) AS name
		,CASE WHEN vws.DOMAIN_STATUS IN ('valid') THEN 'active' WHEN vws.DOMAIN_STATUS IN ('invalid') THEN 'inactive' END AS status 
	FROM daas.dax_10111_domains_with_subdomains_valid_invalid_ml vws
	LEFT JOIN si_dataops_prod.daas.net_new_companies_blacklist_keywords_ao
	 bk ON REGEXP_LIKE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.DOMAIN END, bk.term)
	LEFT JOIN si_dataops_prod.daas.lookup_country_region lcr ON UPPER(TRIM('.' FROM REGEXP_SUBSTR(vws.DOMAIN, '\\.[a-z]+$'))) = lcr.country_code
	LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON vws.DOMAIN = cds.`domain`
	LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds1 ON vws.DOMAIN = cds1.`domain`
	WHERE cds.`domain` IS NULL 
	AND cds1.`domain` IS NULL  
	AND bk.term IS NULL   
) AS SUBQUERRY WHERE status IN ('inactive') 
;  

--
-----------------------------------------------------------------------------------------------------------------------------
-- 

CREATE TABLE daas.dax_10111_domains_with_subdomains_redirected_20250409_ml as  
SELECT DISTINCT PRIMARY_DOMAIN AS domain , DOMAIN_STATUS 
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[a-z]+$')) AS subdomain1
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain2
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain3
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain4
,TRIM('.' FROM REGEXP_SUBSTR(REGEXP_REPLACE(TRIM('./\\' FROM LOWER(DOMAIN)), '/.+', ''), '\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[^.]+\\.[a-z]+$')) AS subdomain5
FROM daas.domain_validation_20250409_ml 
WHERE DOMAIN IS NOT NULL AND DOMAIN_STATUS IN ('redirected') 
;   

--
-----------------------------------------------------------------------------------------------------------------------------
--Data for to be delivered for redirected status (File 3)

--CREATE TABLE daas.DAX_10111_VisitorIntel_Unmatched_redirected_20250409_ml as 
SELECT DISTINCT
	 CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END AS `domain`
	,CASE WHEN lcr.country_code IS NULL OR lcr.country_code IN ('TV', 'AI', 'IO') THEN 'US' WHEN lcr.country_code = 'EU' THEN 'DE' ELSE lcr.country_code END AS countryCode
	,INITCAP(REGEXP_REPLACE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END, '\\..+$', '')) AS name
	,'active' AS status
FROM daas.dax_10111_domains_with_subdomains_redirected_20250409_ml vws
LEFT JOIN si_dataops_prod.daas.net_new_companies_blacklist_keywords_ao
 bk ON 
-- REGEXP_LIKE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END, bk.term)
 REGEXP_LIKE(CASE WHEN LENGTH(vws.subdomain2) > 6 AND REGEXP_COUNT(vws.subdomain2, '\\.') = 2 THEN vws.subdomain2 ELSE vws.domain END, bk.term)
LEFT JOIN si_dataops_prod.daas.lookup_country_region lcr ON UPPER(TRIM('.' FROM REGEXP_SUBSTR(vws.domain, '\\.[a-z]+$'))) = lcr.country_code
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON vws.domain= cds.`domain` 
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds1 ON vws.subdomain1 = cds1.`domain`
WHERE cds.`domain` IS NULL 
AND cds1.`domain` IS NULL  
AND bk.term IS NULL
limit 100
; 

--
-----------------------------------------------------------------------------------------------------------------------------
-- Data for to be delivered (File 4)

WITH prep AS 
(  
SELECT DISTINCT
	 CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END AS `domain`
	,CASE WHEN lcr.country_code IS NULL OR lcr.country_code IN ('TV', 'AI', 'IO') THEN 'US' WHEN lcr.country_code = 'EU' THEN 'DE' ELSE lcr.country_code END AS countryCode
	,INITCAP(REGEXP_REPLACE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END, '\\..+$', '')) AS name
	,'active' AS status
FROM daas.dax_10111_domains_with_subdomains_redirected_20250409_ml vws
LEFT JOIN si_dataops_prod.daas.net_new_companies_blacklist_keywords_ao
 bk ON REGEXP_LIKE(CASE WHEN LENGTH(vws.subdomain1) > 6 AND REGEXP_COUNT(vws.subdomain1, '\\.') = 1 THEN vws.subdomain1 ELSE vws.domain END, bk.term)
LEFT JOIN si_dataops_prod.daas.lookup_country_region lcr ON UPPER(TRIM('.' FROM REGEXP_SUBSTR(vws.domain, '\\.[a-z]+$'))) = lcr.country_code
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON vws.domain= cds.`domain` 
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds1 ON vws.subdomain1 = cds1.`domain`
WHERE cds.`domain` IS NULL 
AND cds1.`domain` IS NULL  
AND bk.term IS NULL  
)                         
SELECT DISTINCT
	 p.`domain` 
	,p.countryCode
	,CASE WHEN rws.`domain` IS NULL THEN rws1.`domain` ELSE rws.`domain` END AS addAlternateDomains
	,'web' AS add_alternate_domain_type
FROM prep p
LEFT JOIN daas.dax_10111_domains_with_subdomains_redirected_20250409_ml rws ON p.`domain` = rws.`domain` 
LEFT JOIN daas.dax_10111_domains_with_subdomains_redirected_20250409_ml rws1 ON p.`domain` = rws1.subdomain1
LEFT JOIN daas.dax_10111_domains_with_subdomains_redirected_20250409_ml rws2 ON p.`domain` = rws2.subdomain2 
WHERE (rws.`domain` IS NOT NULL OR rws1.subdomain1 IS NOT NULL)
AND p.`domain` != CASE WHEN rws.`domain` IS NULL THEN rws1.`domain` ELSE rws.`domain` END
AND NOT REGEXP_LIKE(CASE WHEN rws.`domain` IS NULL THEN rws1.`domain` ELSE rws.`domain` END, '^patreon\\.com$|(^|\\.)login.microsoftonline.com$|(^|\\.)wimeo\\.com$|(^|\\.)twitch\\.tv$|(^|\\.)whatsapp\\.com$|(^|\\.)upwork\\.com$|(^|\\.)etsy\\.com$|^apple\\.|^apps\\.apple\\.com$|^x\\.com$|^okta\\.com$|^afternic\\.com$|^yelp\\.com$|^blogspot\\.com$|^wixsite\\.com$|^linktr\\.ee$|^blogger\\.com$|^business\\.site$|^weebly\\.com$|^squarespace.com$|^squareup.com$|youtube|^meta.com$|^ebay\\.|instagram|amazon|hosting|domain|google|facebook|cloud|linkedin|^co\\.|^com\\.|^edu\\.|github|^gov\\.|^org\\.|salesforce|shopify|wordpress|twitter
')
;     

--
-----------------------------------------------------------------------------------------------------------------------------
-- Data for to be delivered (File 5)

WITH prep AS
(  
SELECT DISTINCT 
	 CASE 
		WHEN cds.primary_domain IS NOT NULL THEN cds.primary_domain
	 	WHEN cds1.primary_domain IS NOT NULL THEN cds1.primary_domain
	 	WHEN cds2.primary_domain IS NOT NULL THEN cds2.primary_domain
	 	WHEN cds3.primary_domain IS NOT NULL THEN cds3.primary_domain
	 	WHEN cds4.primary_domain IS NOT NULL THEN cds4.primary_domain
	 END AS `domain`
	, 
	CASE 
		WHEN cds.primary_domain IS NOT NULL THEN cds.country
	 	WHEN cds1.primary_domain IS NOT NULL THEN cds1.country
	 	WHEN cds2.primary_domain IS NOT NULL THEN cds2.country
	 	WHEN cds3.primary_domain IS NOT NULL THEN cds3.country
	 	WHEN cds4.primary_domain IS NOT NULL THEN cds4.country
	 END AS countryCode
	,vws.`domain` AS addAlternateDomains
	,'web' AS add_alternate_domain_type 
--	,vws.`domain`   
FROM daas.dax_10111_domains_with_subdomains_redirected_20250409_ml vws
LEFT JOIN si_dataops_prod.daas.net_new_companies_blacklist_keywords_ao 
 bk ON REGEXP_LIKE(vws.`domain`, bk.term) 
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON vws.`domain` = cds.domain 
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds1 ON vws.subdomain1 = cds1.domain AND LENGTH(cds1.`domain`) > 6
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds2 ON vws.subdomain2 = cds2.domain AND LENGTH(cds2.`domain`) > 6
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds3 ON vws.subdomain3 = cds3.domain AND LENGTH(cds3.`domain`) > 6
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds4 ON vws.subdomain4 = cds4.domain AND LENGTH(cds4.`domain`) > 6
WHERE
((cds.domain = cds.primary_domain AND cds.company_status IN ('active', 'whitelist'))
OR (cds1.domain = cds1.primary_domain AND cds1.company_status IN ('active', 'whitelist'))
OR (cds2.domain = cds2.primary_domain AND cds2.company_status IN ('active', 'whitelist'))
OR (cds3.domain = cds3.primary_domain AND cds3.company_status IN ('active', 'whitelist'))
OR (cds4.domain = cds4.primary_domain AND cds4.company_status IN ('active', 'whitelist'))) AND bk.term IS NULL
)
SELECT DISTINCT 
	 p.`domain`
	,oc.company_country AS countryCode
	,p.addAlternateDomains
	,p.add_alternate_domain_type
	,COUNT(DISTINCT CASE WHEN ptp.person_source = 'research' THEN ptp.person_id ELSE NULL END) AS HV_count
	,COUNT(DISTINCT CASE WHEN ptp.person_source = 'siq' THEN ptp.person_id ELSE NULL END) AS MV_count
FROM prep p  
LEFT JOIN si_dataops_prod.daas.o_cds oc ON p.`domain` = oc.primary_domain 
LEFT JOIN si_dataops_prod.daas.person_top_positions_20250408_fixed_gr ptp ON oc.company_id = ptp.company_id
LEFT JOIN si_dataops_prod.daas.o_cds_domains_snapshot_ao cds ON p.addAlternateDomains = cds.`domain`
INNER JOIN
			( 
				SELECT DISTINCT cds.primary_domain, cds.country
			 	FROM daas.o_cds_domains_snapshot_ao cds
				WHERE cds.company_status IN ('active', 'whitelist')
				EXCEPT
				SELECT DISTINCT cds.`domain`, cds.country
				FROM daas.o_cds_domains_snapshot_ao cds
				WHERE cds.`domain` != cds.primary_domain			
			) cdsp ON p.`domain` = cdsp.primary_domain AND oc.company_country = cdsp.country
WHERE NOT REGEXP_LIKE(p.`domain`, '^havi\\.com$|^patreon\\.com$|(^|\\.)login.microsoftonline.com$|(^|\\.)wimeo\\.com$|(^|\\.)twitch\\.tv$|(^|\\.)whatsapp\\.com$|(^|\\.)upwork\\.com$|(^|\\.)etsy\\.com$|^apple\\.|^apps\\.apple\\.com$|^x\\.com$|^okta\\.com$|^afternic\\.com$|^yelp\\.com$|^blogspot\\.com$|^wixsite\\.com$|^linktr\\.ee$|^havi\\.com$|^blogger\\.com$|^business\\.site$|^weebly\\.com$|^squarespace.com$|^squareup.com$|youtube|^meta.com$|^ebay\\.|instagram|amazon|hosting|domain|google|facebook|cloud|linkedin|^co\\.|^com\\.|^edu\\.|github|^gov\\.|^org\\.|salesforce|shopify|wordpress|twitter')
AND NOT REGEXP_LIKE(addAlternateDomains, '^patreon\\.com$|(^|\\.)login.microsoftonline.com$|(^|\\.)wimeo\\.com$|(^|\\.)twitch\\.tv$|(^|\\.)whatsapp\\.com$|(^|\\.)upwork\\.com$|(^|\\.)etsy\\.com$|^apple\\.|^apps\\.apple\\.com$|^x\\.com$|^okta\\.com$|^afternic\\.com$|^yelp\\.com$|^blogspot\\.com$|^wixsite\\.com$|^linktr\\.ee$|^blogger\\.com$|^business\\.site$|^weebly\\.com$|^squarespace.com$|^squareup.com$|youtube|^meta.com$|^ebay\\.|instagram|amazon|hosting|domain|google|facebook|cloud|linkedin|^co\\.|^com\\.|^edu\\.|github|^gov\\.|^org\\.|salesforce|shopify|wordpress|twitter')
AND cds.`domain` IS NULL 
GROUP BY 1,2,3,4 ; 

--
-----------------------------------------------------------------------------------------------------------------------------
-- 
