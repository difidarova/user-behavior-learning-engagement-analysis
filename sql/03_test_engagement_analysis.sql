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
-- 03. TEST ENGAGEMENT ANALYSIS
-- Goal:
-- Analyze user interaction with tests and evaluate
-- test engagement across difficulty levels.
-- =====================================================

-- 1. Users Who Started Tests
-- Goal:
-- Measure how many users interacted with tests
-- during the learning process.
-- =====================================================

with company_users as (
   select id as user_id
   from users
   where company_id = 1
),
test_users as (
   select distinct user_id
   from teststart
)
select
   case
       when t.user_id is not null then 'used'
       else 'not used'
   end as segment,
   count(*) as users
from company_users c
left join test_users t on c.user_id = t.user_id
group by 1


-- =====================================================
-- 2. Test Popularity by Difficulty
-- Goal:
-- Analyze the relationship between test difficulty
-- and user participation.
-- =====================================================

with test_cnt as (
 select
   t.test_id,
   count(distinct t.user_id) as users_cnt
 from teststart t
 join users u on u.id = t.user_id
 where u.company_id = 1
 group by t.test_id
)
select
 t.id as test_id,
 t.name as test_name,
 t.complexity,
 tc.users_cnt
from test_cnt tc
join test t on t.id = tc.test_id
order by tc.users_cnt desc