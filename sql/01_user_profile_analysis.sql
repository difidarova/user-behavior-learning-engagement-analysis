-- =====================================================
-- PROJECT:
-- User Behavior & Learning Engagement Analysis
--
-- DESCRIPTION:
-- SQL analysis of user engagement and learning activity
-- on a corporate education platform.
--
-- TOOLS:
-- PostgreSQL, Metabase
-- =====================================================
-- USER PROFILE ANALYSIS
-- Goal: Analyze license activation and user activity
-- =====================================================

-- 1. Total Registered Users
-- Goal:
-- Calculate the total number of purchased licenses
-- for the selected corporate client (company_id = 1).
-- =====================================================

select count(*)
from users
where company_id = 1 -- company_id = 1 refers to the selected corporate client


-- =====================================================
-- 2. Activated vs Non-Activated Accounts
-- Goal:
-- Measure how many purchased licenses were activated.
-- Non-activated accounts indicate underused investment.
-- =====================================================

select is_active, count(*) as cnt
from users
where company_id = 1
group by is_active


-- =====================================================
-- 3. User Activity Segmentation
-- Goal:
-- Segment users based on the number of active days
-- on the platform.
-- =====================================================

with activity as (
	select user_id, date(created_at) as dt from coderun
	union
	select user_id, date(created_at) as dt from codesubmit
	union
	select user_id, date(created_at) as dt from teststart
), company_users as (
	select id as user_id
	from users
	where company_id = 1
), user_days as (
   select
       c.user_id,
       count(distinct a.dt) as active_days
       from company_users c
       left join activity a using (user_id)
       group by c.user_id
)
select
   case
       when active_days = 0 then '0'
       when active_days between 1 and 2 then '1–2'
       when active_days between 3 and 5 then '3–5'
       when active_days between 6 and 10 then '6–10'
       else '11+'
   end as segments,
   count(*) as users
from user_days
group by 1
order by 2 desc