desc application;

-- 1. === DATASET OVERVIEW ===
-- How many customers are included in the final analysis?
select count(distinct id) as number_of_customers 
from application ;

-- How many good vs bad customers are there?
select bad_flag, count(*) as number_of_customer
from application
group by bad_flag;

-- What is the overall bad rate?
select 
	count(*) as total_customer,
    sum(bad_flag) as bad_flag_customer,
    sum(bad_flag) / count(*) * 100 as bad_rate
from application;


-- 2. === CUSTOMER PROFILE ===
-- What is the customer distribution by gender?
select distinct code_gender from application;
select code_gender as gender,
		count(*) as total_customer,
		round(count(*) / sum(count(*)) over() * 100, 2) as customer_percentage
from application
group by code_gender;

-- What is the customer distribution by income type?
select income_group,
		count(*) as total_customer,
        round(count(*) / sum(count(*)) over(), 2) * 100 as customer_percentage
from application
group by income_group;

-- What is the customer distribution by education level?
select name_education_type,
		count(*) as total_customer,
        count(*) / sum(count(*)) over() * 100 as customer_percentage
from application
group by name_education_type;

-- What is the customer distribution by family status?
select name_family_status,
		count(*) as total_customer,
        count(*) / sum(count(*)) over() * 100 as customer_percentage
from application
group by name_family_status
order by count(*) desc;

-- What is the customer distribution by housing type?
select name_housing_type, 
		count(*) as total_customer,
        count(*) / sum(count(*)) over() * 100 as customer_percentage
from application
group by name_housing_type
order by count(*) desc;

-- What are the most common occupations?
select occupation_type,
		count(*) as total_customer,
        count(*) / sum(count(*)) over() * 100 as customer_percentage
from application
group by occupation_type
having not occupation_type = 'Unknown'
order by count(*) desc
limit 1;


-- 4. === DOES CUSTOMERS' AGE ALONE HELP DIFFERENTIATE CREDIT RISK RATE? ===
select age_group, 
		count(*) as total_customer,
        sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by age_group
order by
    case age_group
        when '20-29' then 1
        when '30-39' then 2
        when '40-49' then 3
        when '50-59' then 4
        when '60+' then 5
        else 6
    end;

-- 5. === IS EMPLOYMENT STABILITY ASSOCIATED WITH CREDIT RISK? ===
-- Which employment group has the highest bad rate?
select employment_group,
		count(*) as total_customer,
        sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by employment_group
order by 3 desc
limit 1;
-- Do customers with shorter employment history show higher risk?
select distinct employment_group from application; 
select employment_group,
		sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by employment_group
order by 
	case employment_group
		when 'Unemployed' then 1
        when '0-2 years' then 2
        when '2-5 years' then 3
        when '5-10 years' then 4
        else 5
	end;

-- How does the no-valid-employment-record group compare with employed customers?
select 
	case employment_group
		when 'Unemployed' then 'no valid employment record'
        else 'Employed Customers'
    end as segments,
    sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by segments
order by risk_rate desc;

-- 6. === DO CUSTOMERS WHO OWN A CAR OR PROPERTY SHOW DIFFERENT RISK LEVELS? ===

-- Do car owners have lower bad rates than non-car owners?
select flag_own_car as car_owner,
	sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by flag_own_car
order by risk_rate;

-- Do property owners have lower bad rates than non-property owners?
select flag_own_realty as property_owner,
		sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by flag_own_realty;

-- Which combination has the lowest/highest bad rate? (car owner / property owner / car + property owner)
select 
	case 
		when flag_own_car = 'Y' and flag_own_realty = 'Y' then 'owner of both car and property'
        when flag_own_car = 'N' and flag_own_realty = 'Y' then 'owner of property only'
        when flag_own_realty = 'N' and flag_own_car = 'Y' then 'owner of car only'
        when flag_own_realty = 'N' and flag_own_car = 'N' then 'do not own car nor property'
	end as segments,
    sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by segments;

-- 7. === DOES HOUSEHOLD STRUCTURE RELATE TO CREDIT RISK? ===
-- Does number of children relate to bad rate?
select children_group as number_of_children, 
		count(*) as total_customer,
		sum(bad_flag) / count(*) * 100 as risk_rate
from application
group by children_group
order by 
	case children_group 
		when '0 children' then 1
        when '1-2 children' then 2
        when '3-5 children' then 3
        else 4
	end;
    
-- Do larger households show higher or lower risk?
select distinct fam_members_gr from application;
select 
	fam_members_gr, 
    sum(fam_members_gr) as customer_count,
    sum(bad_flag) / count(bad_flag) * 100 as risk_rate
from application
group by fam_members_gr
order by 
	case fam_members_gr
		when '5+ members' then 1
        when '3-4 members' then 2
        when '2 members' then 3
        else 4
	end;
    
-- Does family status affect credit risk?
select distinct name_family_status from application;

-- 8. === ARE EDUCATION AND OCCUPATION ASSOCIATED WITH CREDIT RISK? === (only include occupation types that have more than 100 customers)

-- Which education groups have the highest bad rate?
select distinct name_education_type from application;
select name_education_type,
		sum(bad_flag) as bad_customer,
		sum(bad_flag) / count(bad_flag) * 100 as risk_rate
from application
group by name_education_type
having count(*) >= 100
order by risk_rate desc limit 1;

-- Which occupations have the highest bad rate?
select occupation_type,
	count(*) as count_customer,
    sum(bad_flag) as bad_customer,
    sum(bad_flag) / count(bad_flag) * 100 as risk_rate
from application
group by occupation_type
having count(*) >= 100
	and sum(bad_flag) >= 10
order by risk_rate desc;

-- 9. HOUSING TYPE AND RISK  === DOES HOUSING SITUATION RELATE TO CREDIT RISK? ===

select name_housing_type,
		count(*) as customer,
		sum(bad_flag) as bad_customer,
		sum(bad_flag) / count(bad_flag) * 100 as risk_rate,
        CASE
			WHEN COUNT(*) >= 300 AND SUM(bad_flag) >= 10 THEN 'Stable'
        ELSE 'Small sample - interpret cautiously'
    END AS reliability_flag
from application
group by name_housing_type
order by risk_rate desc;



-- 10. RISK SEGMENT COMBINATIONS === WHICH COMBINED CUSTOMER SEGMENTS SHOW THE HIGHEST CREDIT RISK? ===


-- Which combination of age, income, and employment group has the highest bad rate?
select age_group, 
		income_group,
        employment_group,
        count(*) as customer,
        sum(bad_flag) as bad_customer,
        sum(bad_flag) / count(bad_flag) * 100 as risk_rate,
        case 
			when count(*) >= 300 and sum(bad_flag) >= 10 then 'Stable'
            else 'Small Sample - Interpret cautiously'
        end as 'reliability_flag'
from application 
group by age_group, income_group, employment_group
order by risk_rate desc ;

-- income_group + employment_group + own_realty
select income_group,
        employment_group,
		flag_own_realty,
        count(*) as customer,
        sum(bad_flag) as bad_customer,
        sum(bad_flag) / count(bad_flag) * 100 as risk_rate,
        case 
			when count(*) >= 300 and sum(bad_flag) >= 10 then 'Stable'
            else 'Small Sample - Interpret cautiously'
        end as 'reliability_flag'
from application 
group by income_group, employment_group, flag_own_realty
order by risk_rate desc ;

-- education + employment_group + income_group
select name_education_type, 
		income_group,
        employment_group,
        count(*) as customer,
        sum(bad_flag) as bad_customer,
        sum(bad_flag) / count(bad_flag) * 100 as risk_rate,
        case 
			when count(*) >= 300 and sum(bad_flag) >= 10 then 'Stable'
            else 'Small Sample - Interpret cautiously'
        end as 'reliability_flag'
from application 
group by name_education_type, income_group, employment_group
order by risk_rate desc ;


-- income + property + children
select 	income_group,
        flag_own_realty,
        children_group,
        count(*) as customer,
        sum(bad_flag) as bad_customer,
        sum(bad_flag) / count(bad_flag) * 100 as risk_rate,
        case 
			when count(*) >= 300 and sum(bad_flag) >= 10 then 'Stable'
            else 'Small Sample - Interpret cautiously'
        end as 'reliability_flag'
from application 
group by income_group, flag_own_realty, children_group
order by risk_rate desc ;