with applications__processing as (
    select * from {{ ref('int_applications__processing') }}
)

select application_id,
       department_id,
       department_name,
       case_coworker,
       service_type_code,
       decision_result,
       received_date,
       conclusion_date,
       initial_processing_days,
       case_status
       from applications__processing