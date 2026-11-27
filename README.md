\# Enterprise Business Intelligence Suite



\## Overview

An end-to-end Business Intelligence project designed to transform raw business data into interactive dashboards, analytical insights, and decision-support reports.



The project demonstrates data preparation, database management, data modelling, KPI development, visualization, and role-based security using Power BI and MySQL.



\## Project Objectives

\- Build a structured data warehouse using fact and dimension tables.

\- Clean and transform raw data.

\- Develop interactive HR analytics dashboards.

\- Monitor employee attrition and workforce KPIs.

\- Implement Row-Level Security (RLS).

\- Create business reports and visualizations for decision-makers.



\## Technologies Used

\- \*\*Power BI Desktop\*\* – Dashboard development and data visualization

\- \*\*MySQL 8.0\*\* – Database management and data warehousing

\- \*\*SQL\*\* – Data transformation, tables, stored procedures and scheduled jobs

\- \*\*DAX\*\* – KPI calculations and analytical measures

\- \*\*Power Query\*\* – Data cleaning and transformation

\- \*\*Microsoft Excel / CSV\*\* – Data sources



\## Dataset

IBM HR Analytics Employee Attrition dataset.



The dataset contains employee-related information, including:

\- Age

\- Department

\- Job role

\- Monthly income

\- Years at company

\- OverTime

\- Attrition



\## Dashboard Features

\- Total Employees

\- Total Attrition

\- Active Employees

\- Attrition Rate

\- Average Monthly Income

\- Average Years at Company

\- Attrition by Department

\- Attrition by Gender

\- Attrition by Age Group

\- Attrition by OverTime

\- Employee details drill-through

\- Department and employee analysis



\## Data Architecture

The project uses a dimensional data model with fact and dimension tables.



\- FactEmployeeAttrition

\- DimEmployee

\- DimJob

\- DimWork

\- DimDepartment

\- DimTravel



The model supports analytical reporting through relationships between fact and dimension tables.



\## Row-Level Security (RLS)

Role-based access control was implemented and tested in Power BI Desktop.



Roles created:

\- North\_Manager\_RLS

\- South\_Manager\_RLS

\- West\_Manager\_RLS



Each role restricts data visibility to its assigned region.



\*\*Note:\*\* Region assignments in this demonstration are simulated for testing RLS. They are not actual employee geographic assignments.



\## Project Structure

```text

Enterprise-BI-Suite/

├── Documentation/

│   ├── Enterprise\_BI\_Suite.pdf

│   ├── Enterprise\_BI\_Suite\_Final\_Project\_Report.pdf

│   └── Enterprise\_BI\_Suite\_README.md

├── PowerBI/

│   └── Enterprise\_BI\_Suite.pbix

├── Presentation/

│   └── Enterprise\_BI\_Suite\_HR\_Analytics\_Sakshi\_Aher.pptx

├── Screenshots/

├── SQL/

│   └── SQL scripts.sql

└── data/

&#x20;   └── raw/

```



\## Dashboard Screenshots



\### Executive Overview

!\[Executive Overview](Screenshots/01\_Executive\_Overview.png)



\### Employee Details

!\[Employee Details](Screenshots/02\_Employee\_Details.png)



\### Department Drill-through

!\[Department Drillthrough](Screenshots/03\_Drillthrough\_RD.png)



\### Row-Level Security Testing

!\[North Manager](Screenshots/04\_RLS\_North\_Manager.png)



!\[South Manager](Screenshots/05\_RLS\_South\_Manager.png)



\## Project Deliverables

\- Power BI dashboard

\- SQL scripts

\- Project report

\- Project presentation

\- Dashboard screenshots

\- Data model and analytical reports



\## How to Use

1\. Clone or download this repository.

2\. Open the Power BI file inside the `PowerBI` folder using Power BI Desktop.

3\. Configure the required data source connections if needed.

4\. Refresh the data.

5\. Explore the dashboards, filters, drill-through pages and analytical visuals.

6\. Review the SQL scripts for database creation and transformation logic.



\## Key Learning Outcomes

\- Data cleaning and transformation

\- SQL database management

\- Data warehouse modelling

\- KPI development using DAX

\- Power BI dashboard development

\- Interactive visual analytics

\- Row-Level Security implementation and testing

\- Business reporting and presentation



\## Author

\*\*Sakshi Aher\*\*  

Computer Engineering Graduate | Data Analytics | Business Intelligence



\---



