# Customer Satisfaction (CSAT) Analytics

## Project Overview
This project analyzes customer satisfaction (CSAT) data to understand customer experience, call center operations, sentiment patterns, and service performance.

The analysis uses MySQL for data exploration and SQL-based analysis, and Power BI for interactive dashboard development.

## Project Objectives
- Analyze customer satisfaction and sentiment distribution.
- Identify trends across call channels and call reasons.
- Evaluate response-time categories and their relationship with CSAT.
- Compare call center performance.
- Explore geographical patterns in customer interactions.
- Provide data-driven recommendations to improve customer experience.

## Tools & Technologies
- **Database:** MySQL
- **Query Language:** SQL
- **Visualization:** Microsoft Power BI
- **Data Analysis:** Excel
- **Documentation:** Microsoft Word and PowerPoint

## Dataset Overview
- **Records analyzed:** 32,941
- **Columns:** 13
- **Analysis period:** October 1–31, 2020
- **Data:** Customer satisfaction, sentiment, call reason, channel, response time, call duration, and geographical information.

## Key Findings
- Negative and Very Negative sentiment together account for 51.87% of records.
- Billing Questions represent 71.22% of total calls.
- Call Center is the largest interaction channel, contributing 32.30% of calls.
- 62.61% of records fall under the Within SLA response-time category.
- California, Texas, and Florida together contribute 30.46% of records.
- Average CSAT scores across channels are relatively close.

**Note:** Zero CSAT values were excluded from average CSAT calculations because their meaning was not established in the dataset.

## Power BI Dashboard
The project includes four dashboard pages:

1. **CSAT Overview** – Overall KPIs, sentiment distribution, and daily trends.
2. **Customer Experience** – CSAT analysis by call reason, channel, sentiment, and response-time category.
3. **Operational Performance** – Call center performance, weekday trends, and call duration.
4. **Geographical Analysis** – Customer interaction distribution by state and city.

## Repository Structure
- `01_Dashboard_Screenshots` – Power BI dashboard screenshots.
- `02_Written_Report` – Detailed project reports and insights.
- `03_Presentation` – Project presentation.
- `04_PowerBI` – Power BI dashboard file.
- `05_SQL_Queries` – SQL scripts used for analysis.

## Data Quality & Limitations
- The connected database contained 32,941 records and 13 columns; this differs from the assignment document's stated 32,942 records and 12 columns.
- October 31 contained only one record, so that date may represent incomplete reporting.
- Zero CSAT values were not interpreted as dissatisfaction.
- Observed relationships are descriptive and should not be interpreted as proof of causation.

## Conclusion
This project demonstrates practical skills in SQL-based data analysis, data validation, KPI development, customer experience analysis, and Power BI dashboard creation. The findings provide insights into customer sentiment, operational patterns, and areas that may benefit from further investigation.
