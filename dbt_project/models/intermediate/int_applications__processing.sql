with applications as (
    select * from {{ ref('stg_application') }}
),
case_links as (
    select * from {{ ref('stg_case_link') }}
),
application_cases as (
    select * from {{ ref('stg_cases') }} where case_type = 'Application'
),
finalized_decisions as (
    select * from {{ ref('stg_decision') }} where status = 'Finalized'
), 
departments as (
    select * from {{ ref('department') }}
)


select a.application_id,
       a.department_id,
       d.department_name,
       --ac.case_id as application_case_id,
       ac.created_by as case_coworker,
       fd.service_type_code,
       fd.result as decision_result,
       a.received_date,
       fd.conclusion_date,
       datediff('day', a.received_date, fd.conclusion_date) as initial_processing_days,
       ac.case_status
       from applications a
inner join case_links cl on a.application_id = cl.source_id --source_id is the application_id in the case_link table
inner join application_cases ac on cl.case_id = ac.case_id 
left join finalized_decisions fd on ac.case_id = fd.case_id 
left join departments d on a.department_id = d.department_id