# Customer Support SLA & Operations Analytics

## Project Overview

An end-to-end business analytics project designed to evaluate customer support operations, measure Service Level Agreement (SLA) compliance, identify operational bottlenecks, and deliver actionable recommendations to improve service efficiency and customer satisfaction.

The project integrates Python, PostgreSQL, Power BI, and Excel to transform raw support ticket data into decision-ready business intelligence.

## Business Objectives

- Evaluate first-response and resolution SLA compliance.
- Identify underperforming support channels and operational bottlenecks.
- Analyze agent workload, SLA performance, and customer satisfaction.
- Assess unresolved tickets and high-priority backlog.
- Understand weekly support demand for workforce planning.
- Develop measurable management recommendations and SLA improvement scenarios.

## Dataset Overview

| Attribute | Details |
|---|---|
| Dataset | Technical Support Dataset |
| Total Tickets | 2,330 |
| Original Features | 22 |
| Processed Features | 24 |
| Reporting View Features | 31 |
| Support Agents | 8 |
| Countries | 12 |
| Analysis Period | 2023 |
| Support Channels | Email, Chat, Phone |

## Tools & Technologies

| Tool | Application |
|---|---|
| Python — Pandas, NumPy | Data cleaning, validation and SLA classification |
| PostgreSQL | Business analysis, KPI calculations and reporting view |
| Power BI | Data modelling, DAX and interactive dashboards |
| Microsoft Excel | Management action planning and What-If Analysis |
| Jupyter Notebook | Reproducible data preparation workflow |

## End-to-End Analytics Workflow

Raw Dataset → Python Data Cleaning & SLA Validation → PostgreSQL Business Analysis → Power BI Dashboards → Excel Management Action Plan & What-If Analysis

### 1. Python — Data Preparation & Validation

- Performed exploratory data profiling and duplicate detection.
- Validated categorical fields and standardized text values.
- Converted six timestamp columns into datetime format.
- Investigated missing timestamps based on ticket lifecycle.
- Derived first-response and resolution SLA classifications using actual timestamps and expected deadlines.
- Identified 14 verifiable first-response SLA classification discrepancies.
- Preserved original SLA classifications for transparency.
- Exported the cleaned dataset for PostgreSQL analysis.

### 2. PostgreSQL — Business Analytics

Developed SQL queries to analyze:

- Ticket volume and distribution
- Overall SLA compliance
- Channel and priority-level SLA performance
- Agent workload, SLA compliance and CSAT
- Product-level support demand
- Average response and resolution times
- Operational backlog
- Customer satisfaction and survey coverage
- Weekly ticket demand and week-over-week growth

SQL techniques include conditional aggregation, CTEs, window functions, subqueries, UNION ALL, GROUPING SETS, timestamp calculations and reporting views.

Created a centralized reporting view, `vw_support_analytics`, to support Power BI integration.

### 3. Power BI — Interactive Business Intelligence

Developed a two-page interactive dashboard using a dedicated date table, data modelling, DAX measures and dynamic slicers.

#### Page 1 — Executive Overview

![Executive Overview](./screenshots/executive_overview.png)

- Overall SLA performance
- Average response and resolution times
- Weekly ticket volume
- Ticket status distribution
- Priority and channel-level SLA performance
- Operational backlog

#### Page 2 — Agent Performance & Operational Bottlenecks

![Agent Performance](./screenshots/agent_performance.png)

- Agent workload and SLA performance
- Customer satisfaction by agent
- Product-level support demand
- High-priority backlog
- Support group performance

Page 3&4. Excel — Management Action Plan & What-If Analysis

Translated analytical findings into six proposed management actions with measurable targets, responsible teams, priorities and implementation timelines.

Applied Excel Goal Seek to estimate the improvement required to achieve 90% resolution SLA compliance.

#### Management Action Plan

![Management Action Plan](./screenshots/management_action_plan.png)

#### SLA What-If Analysis

![SLA What-If Analysis](./screenshots/sla_what_if_analysis.png)

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Tickets | 2,330 |
| First Response SLA Compliance | 87.93% |
| Resolution SLA Compliance | 80.86% |
| Average First Response Time | 26.07 minutes |
| Average Resolution Time | 33.24 hours |
| Unresolved Tickets | 418 |
| Backlog Percentage | 17.94% |
| High-Priority Backlog | 68 |
| Customer Satisfaction (CSAT) | 56.69% |
| Survey Coverage | 50.34% |

## Key Business Insights & Recommendations

| Business Insight | Recommended Action |
|---|---|
| Resolution SLA trails first-response SLA by 7.07 percentage points. | Investigate resolution delays and improve escalation workflows. |
| Phone support has the lowest first-response SLA compliance at 76.02%. | Review staffing levels and call queue management. |
| 418 tickets remain unresolved, including 68 high-priority tickets. | Prioritize critical pending cases and monitor backlog. |
| First-line support accounts for 49 high-priority unresolved tickets. | Focus backlog reduction efforts on first-line support. |
| CSAT stands at 56.69%. | Investigate customer feedback and strengthen quality coaching. |
| The top two product groups generate approximately 71% of support demand. | Improve product documentation and self-service resources. |
| Agent workload ranges from 177 to 367 tickets. | Review ticket allocation based on capacity and case complexity. |

## SLA Improvement — What-If Analysis

| Metric | Current | Proposed Scenario |
|---|---:|---:|
| Verifiable Resolution Tickets | 1,912 | 1,912 |
| Tickets Within SLA | 1,546 | 1,721 |
| SLA Violations | 366 | 191 |
| Resolution SLA Compliance | 80.86% | 90.01% |

**Scenario finding:** Achieving at least 90% resolution SLA compliance requires preventing 175 SLA violations, equivalent to a 47.81% reduction in existing violations, assuming constant verifiable ticket volume.

This represents a hypothetical improvement scenario rather than an achieved business outcome.

## Repository Structure

```text
customer-support-sla-operations-analytics/
├── data/
│   ├── raw/
│   └── processed/
├── notebooks/
│   └── 01_data_cleaning.ipynb
├── sql/
│   └── 02_support_analytics.sql
├── powerbi/
│   └── Customer_Support_Analytics.pbix
├── excel/
│   └── Management_Action_Plan.xlsx
├── screenshots/
│   ├── executive_overview.png
│   ├── agent_performance.png
│   └── sla_what_if_analysis.png
└── README.md
```

## Reproducing the Analysis

1. Place the original dataset in the `data/raw/` directory.
2. Install Pandas, NumPy and Jupyter Notebook.
3. Execute `01_data_cleaning.ipynb` sequentially.
4. Create the PostgreSQL table and import the processed CSV.
5. Execute the SQL analytical queries and create the reporting view.
6. Open the Power BI file and configure the PostgreSQL connection if refreshing the data.
7. Review the Excel Management Action Plan and Goal Seek scenario.

## Analytical Assumptions & Limitations

- SLA compliance excludes tickets whose SLA outcomes cannot be verified from available timestamps.
- Response and resolution durations represent elapsed calendar time, not business hours.
- CSAT is calculated as the percentage of available survey ratings greater than or equal to four.
- Survey coverage limits the generalizability of customer satisfaction findings.
- Backlog represents the dataset snapshot rather than a live operational queue.
- Agent performance should be interpreted alongside ticket complexity and available capacity.
- Management targets are proposed recommendations, not implemented outcomes.

## Conclusion

This project demonstrates an end-to-end analytics workflow that connects data quality validation, SQL-based business analysis, interactive reporting and quantitative decision support.

The analysis identifies opportunities to improve SLA compliance, optimize support operations, reduce backlog and strengthen customer experience.

## Author

**Syed Dilshad**

Customer Support Professional | Aspiring Data Analyst / Business Analyst

[LinkedIn](https://www.linkedin.com/in/syed-dilshad-dataanalyst/) | [GitHub](https://github.com/syeddilshad)
