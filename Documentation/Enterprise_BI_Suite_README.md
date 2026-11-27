# Enterprise Business Intelligence Suite --- HR Analytics

## Project Overview

An end-to-end HR analytics and business intelligence project built using
the IBM HR Analytics Employee Attrition dataset. The solution prepares
employee data, stores it in a MySQL warehouse, and presents interactive
insights in Power BI.

## Objectives

-   Analyze employee attrition and workforce characteristics.
-   Organize data into fact and dimension tables.
-   Automate warehouse loading using SQL procedures.
-   Build an interactive executive dashboard.
-   Provide department-level employee drill-through.
-   Demonstrate Row-Level Security (RLS) by region.

## Dataset

IBM HR Analytics Employee Attrition dataset (Kaggle), containing 1,470
employee records.

## Technology Stack

-   MySQL 8.0 --- database, warehouse tables, SQL transformations and
    stored procedure
-   Power BI Desktop --- data model, DAX measures, dashboard,
    drill-through and RLS
-   Power Query --- data import and shaping within Power BI
-   SQL scheduled jobs / stored procedure --- data movement alternative
    to Azure Data Factory
-   Excel/CSV --- source dataset

## Architecture

1.  Source employee attrition CSV.
2.  Load and transform data in MySQL.
3.  Organize data into dimension and fact tables.
4.  Execute the warehouse load procedure.
5.  Connect Power BI to the warehouse.
6.  Create relationships, measures, report pages and RLS roles.
7.  Refresh locally and export dashboard PDF for offline sharing.

## Warehouse Design

Warehouse tables include: - `dim_employee` - `dim_job` - `dim_work` -
`fact_hr_attrition` - `hr_attrition_raw` (raw/source table)

Stored procedure: `sp_load_hr_warehouse`

## Dashboard Features

-   KPI cards: Total Employees, Total Attrition, Active Employees,
    Attrition Rate, Average Monthly Income, Average Years at Company.
-   Attrition analysis by department, age group, gender and overtime.
-   Interactive slicers.
-   Employee Details page.
-   Department drill-through.
-   Regional Row-Level Security roles: North, South and West.

## Key Results

-   Total employees: 1,470
-   Employees with attrition: 237
-   Active employees: 1,233
-   Attrition rate: 16.12%

## RLS Demonstration

Roles created and tested in Power BI Desktop: - `North_Manager_RLS` -
`South_Manager_RLS` - `West_Manager_RLS`

**Note:** The region assignments in this demonstration are synthetic and
created for showcasing RLS. They are not actual employee territories.
Replace them with authorized real regional mappings before business
deployment.

## How to Use

1.  Open `PowerBI/Enterprise_BI_Suite.pbix` in Power BI Desktop.
2.  Refresh the data if the MySQL connection and local environment are
    available.
3.  Explore the Executive Overview page and use slicers.
4.  Right-click a department chart data point and choose Drill through →
    Employee Details.
5.  Use Modeling → View as to test the regional RLS roles.

## Deliverables

-   Power BI Desktop report (`.pbix`)
-   Dashboard PDF export
-   One-page user guide
-   Screenshots documenting dashboard, drill-through and RLS tests
-   SQL scripts, source data and project presentation (as available)

## Limitations / Future Improvements

-   Publishing to Power BI Service and cloud scheduled refresh were not
    completed because an eligible organizational account was
    unavailable.
-   Add a real date dimension and historical HR snapshots if time-based
    YTD, year-over-year and rolling measures are required.
-   Connect RLS roles to verified employee-region mapping for production
    use.
-   Add a documented refresh schedule, gateway and deployment process
    when an authorized environment is available.

## Project Status

Core data preparation, warehouse design, dashboard, drill-through and
desktop RLS testing are completed. Online publishing and cloud refresh
are pending account access.
