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
-- 04. USER FUNNEL ANALYSIS
-- Goal:
-- Visualize user drop-off across key stages
-- of the learning journey:
-- purchased licenses → activated accounts →
-- solved tasks → started tests.
-- =====================================================

with students as (
   select id as user_id, is_active
   from users
   where company_id = 1
),
problems as (
   select distinct user_id
   from codesubmit
   join students using (user_id)
),
tests as (
   select distinct user_id
   from teststart
   join students using (user_id)
),
steps as (
	select
		1 as step_order,
		'Купленные лицензии' as step_name,
		count(*) as users
	from students
	union all
	select
		2 as step_order,
		'Активированные аккаунты' as step_name,
		count(*) filter (where is_active = 1) as users
	from students
	union all
	select
		3 as step_order,
		'Решали задачи' as step_name,
		count(*) as users
	from problems
	union all
	select
		4 as step_order,
		'Проходили тесты' as step_name,
		count(*) as users
	from tests
)
select
	step_order,
	step_name,
	users
from steps