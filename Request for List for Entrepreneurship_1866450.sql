-- ALUMNI IN SAN FRANCISCO BAY AREA — Class Years 2000-2021 (FINAL)--
with
spouse_join as (
select
	c.id as contact_id,
	sp.ucinn_ascendv2__spouse_no_trustee_formula__c as spouse_full_name
from
	ascend_replica.contact c
left join ascend_replica.contact sp on
	sp.ucinn_ascendv2__Donor_ID__c = c.ucinn_ascendv2__spouse_donor_id_no_trustee_formula__c),
degree_info as (
select
	d.ucinn_ascendv2__contact__c as contact_id,
	STRING_AGG(distinct ao.name, '; ') as academic_organization,
	STRING_AGG(distinct major1.name, '; ') as major_code,
	STRING_AGG(distinct major2.name, '; ') as second_major_code,
	STRING_AGG(distinct minor1.name, '; ') as minor_code
from
	ascend_replica.ucinn_ascendv2__degree_information__c d
left join ascend_replica.ucinn_ascendv2__academic_organization__c ao on
	ao.id = d.lu_academic_organization__c
left join ascend_replica.ucinn_ascendv2__Post_Code__c major1 on
	major1.id = d.lu_major_code__c
left join ascend_replica.ucinn_ascendv2__Post_Code__c major2 on
	major2.id = d.lu_second_major_code__c
left join ascend_replica.ucinn_ascendv2__Post_Code__c minor1 on
	minor1.id = d.lu_minor_code__c
group by
	d.ucinn_ascendv2__contact__c),
business_info as (
select
	a.ucinn_ascendv2__contact__c as contact_id,
	a.ucinn_ascendv2__business_title__c as business_title,
	a.ucinn_ascendv2__related_account_name_formula__c as company_name
from
	ascend_replica.ucinn_ascendv2__affiliation__c a
where
	a.ucinn_ascendv2__constituent_role__c = 'Employee'
	and a.ucinn_ascendv2__status__c = 'Current'
	and a.ucinn_ascendv2__end_date__c is null
	and a.lu_primary_job__c = true),
business_address as (
select
	ar.ucinn_ascendv2__contact__c as contact_id,
	addr.ucinn_ascendv2__address_line_1__c as business_street1,
	addr.ucinn_ascendv2__address_line_2__c as business_street2,
	addr.ucinn_ascendv2__city__c as business_city,
	addr.ucinn_ascendv2__state__c as business_state,
	addr.ucinn_ascendv2__postal_code__c as business_zip
from
	ascend_replica.ucinn_ascendv2__Address_Relation__c ar
join ascend_replica.ucinn_ascendv2__Address__c addr on
	addr.id = ar.ucinn_ascendv2__address__c
where
	ar.ucinn_ascendv2__type__c = 'Business'
	and (ar.ucinn_ascendv2__end_date__c is null
		or ar.ucinn_ascendv2__end_date__c > CURRENT_DATE))
select
	c.ucinn_ascendv2__External_System_ID__c as banner_id,
	c.ucinn_ascendv2__Donor_ID__c as donor_id,
	c.firstname || ' ' || c.lastname as full_name,
	c.ucinn_ascendv2__primary_contact_type__c as primary_constituent_type,
	c.ucinn_ascendv2__preferred_class_year__c as preferred_class_year,
	regexp_replace(replace(c.lu_household_primary_relationship_manage__c, '&#39;', ''''), '<[^>]+>', '', 'g') as household_primary_relationship_manager,
	sj.spouse_full_name,
	c.lu_donor_status__c as donor_status,
	di.academic_organization,
	di.major_code,
	di.second_major_code,
	di.minor_code,
	c.email as preferred_email,
	c.ucinn_ascendv2__preferred_address_line_1__c as preferred_address,
	bi.business_title,
	ba.business_street1 || coalesce(', ' || ba.business_street2, '') || ', ' || ba.business_city || ', ' || ba.business_state || ' ' || ba.business_zip as business_address,
	bi.company_name,
	c.lu_preferred_region_name__c as preferred_region_name,
	c.ucinn_ascendv2__preferred_address_county__c as preferred_address_county,
	c.ucinn_ascendv2__preferred_address_city__c as preferred_address_city,
	c.ucinn_ascendv2__preferred_address_state__c as preferred_address_state,
	c.lu_pg_prospects__c as pg_prospects,
	c.lu_current_trustee__c as current_trustee,
	c.lu_total_campaign_cash_recognition__c as total_campaign_cash_recognition,
	case
		when c.lu_preferred_region_name__c is null then 'MISSING REGION - CHECK'
		else 'OK'
	end as region_flag
from
	ascend_replica.contact c 
	left join spouse_join sj on
	sj.contact_id = c.id 
	left join degree_info di on
	di.contact_id = c.id 
	left join business_info bi on
	bi.contact_id = c.id 
	left join business_address ba on
	ba.contact_id = c.id
where
	c.ucinn_ascendv2__primary_contact_type__c in ('Alum - Undergraduate', 'Alum - Graduate', 'Alum - Non-Degreed')
	and c.ucinn_ascendv2__preferred_class_year__c in ( '2000', '2001', '2002', '2003', '2004', '2005', '2006', '2007', '2008', '2009', '2010', '2011', '2012', '2013', '2014', '2015', '2016', '2017', '2018', '2019', '2020', '2021' )
	and ( c.lu_preferred_region_name__c = 'San Francisco Bay Area'
		or ( c.ucinn_ascendv2__preferred_address_state__c = 'CA'
			and c.ucinn_ascendv2__preferred_address_city__c in (
			select
				distinct cc.ucinn_ascendv2__preferred_address_city__c
			from
				ascend_replica.contact cc
			where
				cc.lu_preferred_region_name__c = 'San Francisco Bay Area' ) ) )
order by
	c.lastname,
	c.firstname;