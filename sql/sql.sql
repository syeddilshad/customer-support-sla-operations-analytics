
-- Query 1 — Create table

CREATE TABLE IF NOT EXISTS support_tickets (
    status VARCHAR(30) NOT NULL,
    ticket_id INTEGER PRIMARY KEY,
    priority VARCHAR(20) NOT NULL,
    source VARCHAR(30) NOT NULL,
    topic VARCHAR(100) NOT NULL,
    agent_group VARCHAR(50) NOT NULL,
    agent_name VARCHAR(100) NOT NULL,
    created_time TIMESTAMP NOT NULL,
    expected_sla_to_resolve TIMESTAMP NOT NULL,
    expected_sla_to_first_response TIMESTAMP NOT NULL,
    first_response_time TIMESTAMP,
    sla_for_first_response VARCHAR(30) NOT NULL,
    resolution_time TIMESTAMP,
    sla_for_resolution VARCHAR(30) NOT NULL,
    close_time TIMESTAMP,
    agent_interactions NUMERIC,
    survey_results NUMERIC,
    product_group VARCHAR(100) NOT NULL,
    support_level VARCHAR(50) NOT NULL,
    country VARCHAR(100) NOT NULL,
    latitude NUMERIC(10,7) NOT NULL,
    longitude NUMERIC(10,7) NOT NULL,
    actual_first_response_sla VARCHAR(30) NOT NULL,
    actual_resolution_sla VARCHAR(30) NOT NULL
);

-- Import cleaned_support_dataset.csv using
-- pgAdmin Import/Export Data.
-- Format: CSV
-- Header: Yes
-- Delimiter: Comma
-- Import into an empty table only.

-- Query 2 — Ticket volume and distribution
-- Business question: What is the overall ticket distribution across status and priority?

SELECT
    'Status' AS dimension,
    status AS category,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY status

UNION ALL

SELECT
    'Priority' AS dimension,
    priority AS category,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY priority

ORDER BY dimension, total_tickets DESC;

-- Query 3 — Overall SLA performance
-- Business question: How effectively does the support team meet response and resolution deadlines?

WITH sla_data AS (
    SELECT
        'First Response' AS sla_type,
        actual_first_response_sla AS sla_status
    FROM support_tickets

    UNION ALL

    SELECT
        'Resolution' AS sla_type,
        actual_resolution_sla AS sla_status
    FROM support_tickets
)

SELECT
    sla_type,
    COUNT(*) AS total_tickets,

    COUNT(*) FILTER (
        WHERE sla_status = 'Missing'
    ) AS missing_tickets,

    COUNT(*) FILTER (
        WHERE sla_status <> 'Missing'
    ) AS verifiable_tickets,

    COUNT(*) FILTER (
        WHERE sla_status = 'Within SLA'
    ) AS within_sla_tickets,

    COUNT(*) FILTER (
        WHERE sla_status = 'SLA Violated'
    ) AS violated_tickets,

    ROUND(
        COUNT(*) FILTER (
            WHERE sla_status = 'Within SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE sla_status <> 'Missing'
            ), 0
        ), 2
    ) AS compliance_percentage

FROM sla_data
GROUP BY sla_type
ORDER BY sla_type;

-- Query 4 — SLA performance by priority and channel
-- Business question: Which priorities and support channels experience the highest SLA violation rates?

WITH sla_segments AS (
    SELECT
        'Priority' AS dimension,
        priority AS category,
        actual_first_response_sla AS response_sla,
        actual_resolution_sla AS resolution_sla
    FROM support_tickets

    UNION ALL

    SELECT
        'Channel' AS dimension,
        source AS category,
        actual_first_response_sla AS response_sla,
        actual_resolution_sla AS resolution_sla
    FROM support_tickets
)

SELECT
    dimension,
    category,
    COUNT(*) AS total_tickets,

    COUNT(*) FILTER (
        WHERE response_sla <> 'Missing'
    ) AS verifiable_response_tickets,

    COUNT(*) FILTER (
        WHERE response_sla = 'SLA Violated'
    ) AS response_violations,

    ROUND(
        COUNT(*) FILTER (
            WHERE response_sla = 'Within SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE response_sla <> 'Missing'
            ), 0
        ), 2
    ) AS response_compliance_pct,

    ROUND(
        COUNT(*) FILTER (
            WHERE response_sla = 'SLA Violated'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE response_sla <> 'Missing'
            ), 0
        ), 2
    ) AS response_violation_pct,

    ROUND(
        COUNT(*) FILTER (
            WHERE resolution_sla = 'Within SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE resolution_sla <> 'Missing'
            ), 0
        ), 2
    ) AS resolution_compliance_pct

FROM sla_segments
GROUP BY dimension, category
ORDER BY dimension, response_violation_pct DESC;

-- Query 5 — Agent performance analysis
-- Business question: How do agent workload, SLA compliance and customer satisfaction vary?

SELECT
    agent_name,
    COUNT(*) AS total_tickets,

    COUNT(*) FILTER (
        WHERE actual_first_response_sla <> 'Missing'
    ) AS verifiable_response_tickets,

    ROUND(
        COUNT(*) FILTER (
            WHERE actual_first_response_sla = 'Within SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE actual_first_response_sla <> 'Missing'
            ), 0
        ), 2
    ) AS response_compliance_pct,

    COUNT(*) FILTER (
        WHERE actual_resolution_sla <> 'Missing'
    ) AS verifiable_resolution_tickets,

    ROUND(
        COUNT(*) FILTER (
            WHERE actual_resolution_sla = 'Within SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE actual_resolution_sla <> 'Missing'
            ), 0
        ), 2
    ) AS resolution_compliance_pct,

    COUNT(survey_results) AS survey_responses,

    ROUND(
        COUNT(*) FILTER (
            WHERE survey_results >= 4
        ) * 100.0 /
        NULLIF(COUNT(survey_results), 0), 2
    ) AS csat_pct

FROM support_tickets
GROUP BY agent_name
ORDER BY total_tickets DESC;

-- Query 6 — Product demand analysis
-- Business question: Which product groups generate the highest support demand?

SELECT
    product_group,
    COUNT(*) AS total_tickets,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM support_tickets),
        2
    ) AS ticket_percentage

FROM support_tickets
GROUP BY product_group
ORDER BY total_tickets DESC;

-- Query 7 — Average response and resolution time
-- Business question: How much elapsed time does the support team take to respond and resolve tickets?

SELECT
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM
                (first_response_time - created_time)
            ) / 60
        ), 2
    ) AS avg_first_response_minutes,

    ROUND(
        AVG(
            EXTRACT(EPOCH FROM
                (resolution_time - created_time)
            ) / 3600
        ), 2
    ) AS avg_resolution_hours

FROM support_tickets;

-- Query 8 — Backlog and operational risk
-- Business question: How much unresolved workload exists, and where is it concentrated?

SELECT
    CASE
        WHEN GROUPING(agent_group) = 1
        THEN 'Overall'
        ELSE agent_group
    END AS support_group,

    COUNT(*) AS total_tickets,

    COUNT(*) FILTER (
        WHERE status IN ('Open', 'In progress')
    ) AS unresolved_tickets,

    ROUND(
        COUNT(*) FILTER (
            WHERE status IN ('Open', 'In progress')
        ) * 100.0 /
        NULLIF(COUNT(*), 0), 2
    ) AS backlog_percentage,

    COUNT(*) FILTER (
        WHERE status IN ('Open', 'In progress')
        AND priority = 'High'
    ) AS high_priority_backlog

FROM support_tickets

GROUP BY GROUPING SETS (
    (),
    (agent_group)
)

ORDER BY GROUPING(agent_group) DESC,
         unresolved_tickets DESC;

-- Query 9 — Customer satisfaction analysis
-- Business question: How satisfied are customers, and how much survey feedback is available?

SELECT
    COUNT(survey_results) AS total_survey_responses,

    ROUND(
        AVG(survey_results), 2
    ) AS avg_survey_rating,

    ROUND(
        COUNT(survey_results) * 100.0 /
        NULLIF(COUNT(*), 0), 2
    ) AS survey_coverage_percentage,

    ROUND(
        COUNT(*) FILTER (
            WHERE survey_results >= 4
        ) * 100.0 /
        NULLIF(COUNT(survey_results), 0), 2
    ) AS csat_percentage

FROM support_tickets;

-- Query 10 — Weekly ticket demand and WoW growth
-- Business question: How does weekly support demand fluctuate over time?

WITH weekly_tickets AS (
    SELECT
        DATE_TRUNC('week', created_time)::DATE AS week_start,
        COUNT(*) AS total_tickets

    FROM support_tickets
    GROUP BY DATE_TRUNC('week', created_time)::DATE
),

weekly_comparison AS (
    SELECT
        week_start,
        total_tickets,

        LAG(total_tickets) OVER (
            ORDER BY week_start
        ) AS previous_week_tickets

    FROM weekly_tickets
)

SELECT
    week_start,
    total_tickets,
    previous_week_tickets,

    ROUND(
        (total_tickets - previous_week_tickets) * 100.0 /
        NULLIF(previous_week_tickets, 0), 2
    ) AS wow_growth_percentage

FROM weekly_comparison
ORDER BY week_start;

-- Query 11 — Create Power BI reporting view
-- Purpose: Prepare a centralized reporting layer for Power BI.

CREATE OR REPLACE VIEW vw_support_analytics AS

SELECT
    *,

    created_time::DATE AS ticket_date,

    DATE_TRUNC('week', created_time)::DATE AS week_start,

    ROUND(
        EXTRACT(EPOCH FROM
            (first_response_time - created_time)
        ) / 60, 2
    ) AS first_response_minutes,

    ROUND(
        EXTRACT(EPOCH FROM
            (resolution_time - created_time)
        ) / 3600, 2
    ) AS resolution_hours,

    CASE
        WHEN status IN ('Open', 'In progress')
        THEN 1
        ELSE 0
    END AS backlog_flag,

    CASE
        WHEN status IN ('Open', 'In progress')
        AND priority = 'High'
        THEN 1
        ELSE 0
    END AS high_priority_backlog_flag,

    CASE
        WHEN survey_results IS NULL THEN NULL
        WHEN survey_results >= 4 THEN 1
        ELSE 0
    END AS satisfied_customer_flag

FROM support_tickets;
