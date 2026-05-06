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
-- 02. PROBLEM SOLVING ANALYSIS
-- Goal: Analyze task difficulty, completion rates,
-- and student performance.
-- =====================================================


-- 1. Task Difficulty Distribution
-- Goal:
-- Analyze the distribution of task difficulty levels
-- available to corporate users.
-- =====================================================

with problems as (
	select p.id, p.complexity
	from problem p
	join problem_to_company ptc
	on p.id = ptc.problem_id
	where ptc.company_id = 1
)
select
	case
		when complexity = 1 then 'easy'
		when complexity = 2 then 'medium'
		else 'hard'
	end as complexity_label,
	round(100.0 * count(*) / (select count(*) from problems), 2) as pct
from problems
group by complexity
order by complexity

-- =====================================================
-- 2. Overall Task Success Rate
-- Goal:
-- Calculate the overall task completion success rate
-- for corporate users.
-- =====================================================

select cast(count(case when is_false=0 then 1 end) as numeric)/count(*)
from codesubmit c
join users u on c.user_id = u.id
where u.company_id=1


-- =====================================================
-- 3. Performance Segmentation
-- Goal:
-- Segment users by task performance level
-- based on their success rates.
-- =====================================================

with data as(
	select
	    user_id,
	    count(problem_id) as attempts,
	    count(distinct case when is_false = 0 then problem_id end) as completed,
	    round(100.0 * count(distinct case when is_false = 0 then problem_id end)
	          / count(problem_id), 2) as success_rate
	from codesubmit
	where is_false = 0
		and user_id in (select id from users where company_id = 1)
	group by user_id
	order by success_rate
)
select
   case
       when success_rate < 60 then 'low (<60%)'
       when success_rate between 60 and 80 then 'medium (60–80%)'
       else 'high (>80%)'
   end as performance_segment,
   count(*) as students
from data
group by performance_segment
order by 2


-- =====================================================
-- 4. User-Problem Completion Pivot Table
-- Goal:
-- Create a matrix showing which tasks were completed
-- by individual users.
-- =====================================================

select
   email,
   p.name,
   max(case when is_false=0 then 1 when is_false=1 then 0 end) as is_done
from codesubmit c
join problem p on c.problem_id=p.id
join users on c.user_id=users.id
join company cm on cm.id=users.company_id
where cm.name = 'Client 1'
group by 1,2
