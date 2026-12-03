{{ config(materialized='table') }}

with joined as (
    select
        case a.department_id
            when 'D1' then 'Nord'
            when 'D2' then 'Nord'
            when 'D3' then 'sykehjem fjordtun'
            else 'KORTTID'
        end as dept,
        coalesce(sa.service_type_code, d.service_type_code) as "Service Type",
        a.application_id as app_id,
        strftime(a.registered_at, '%d.%m.%Y') as date1,
        date_diff('day', cast(a.registered_at as date), coalesce(d.conclusion_date, current_date)) as wait,
        case when d.result = 'Approved' then 1 else 0 end as approved
    from {{ source('raw', 'decision') }} as d
    left join {{ source('raw', 'case_link') }} as cl on cl.case_id = d.case_id
    left join {{ source('raw', 'application') }} as a on a.application_id = cl.source_id
    left join {{ source('raw', 'service_assignment') }} as sa on sa.case_id = d.case_id
    where d.conclusion_date <= '2026-09-30' or d.status != 'Finalized'
),

dept_means as (
    select dept, avg(wait) as dept_mean from joined group by dept
)

select
    joined.*,
    (select avg(dept_mean) from dept_means) as avg,
    cast(round(100.0 * sum(approved) over (partition by dept) / count(*) over (partition by dept)) as varchar) || '%' as pct
from joined
