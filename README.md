> **Recruiter quick view**  
> Olist e-commerce sales, customer, product, payment, review and delivery analysis.  
> **Core stack:** SQL · MySQL · Power BI · DAX · Power Query  
> **Project type:** Portfolio / learning project. See the sections below for dataset provenance, implementation details, setup and limitations.  
> **Author:** Syed Mohammed Saad · [Portfolio](https://syedmohammedsaad.github.io) · [GitHub](https://github.com/syedmohammedsaad)

---

# 📊 E-Commerce Sales Analytics

## 📌 Project Overview

An end-to-end E-Commerce Sales Analytics project focused on analyzing sales performance, product and category revenue, customer behavior, delivery performance, payment methods, and customer reviews.

The project uses SQL for business analysis and Power BI for interactive dashboard development to transform raw E-Commerce data into meaningful business insights and actionable recommendations.

## 🎯 Project Objectives

- Analyze overall E-Commerce sales and revenue performance.
- Perform data import, cleaning, validation, and transformation.
- Conduct SQL-based business analysis.
- Analyze product and category performance.
- Understand customer purchasing and retention behavior.
- Evaluate seller and delivery performance.
- Analyze payment methods and transaction patterns.
- Analyze customer review scores.
- Develop an interactive Power BI dashboard.
- Generate actionable business insights and recommendations.

## 🛠️ Technologies Used

- SQL
- Microsoft Excel
- Power BI
- DAX
- Power Query
- Data Visualization
- Git & GitHub

## 📂 Dataset

The analysis is based on the Olist Brazilian E-Commerce dataset.

The project includes data related to:

- Customers
- Orders
- Order Items
- Products
- Payments
- Reviews
- Sellers
- Geolocation
- Product Category Translation

## 🔄 Project Workflow

1. Data Collection
2. Data Import into SQL
3. Data Cleaning & Validation
4. SQL Business Analysis
5. Data Preparation for Power BI
6. Power BI Dashboard Development
7. Business Insights
8. Business Recommendations

## 🗄️ SQL Analysis

The project contains SQL scripts covering different areas of E-Commerce business performance.

### SQL Scripts

- `01_Data_Import_Validation.sql`
- `02_Business_Analysis.sql`
- `03_PowerBI_Views.sql`

### SQL Analysis Areas

- Executive KPIs
- Monthly Sales & Revenue
- Product Performance
- Category Performance
- Customer Retention
- Customer Geography
- Seller Performance
- Delivery Performance
- Payment Performance
- Customer Reviews

## 📈 Key Findings

- Total product revenue is approximately **13.59M**.
- Total sales value is approximately **15.84M**.
- Approximately **96K orders** were delivered.
- Approximately **88.65K orders** were delivered on time.
- Approximately **7.83K orders** were delivered late.
- On-time delivery performance is approximately **91.89%**.
- Average delivery time is approximately **12.50 days**.
- **Health & Beauty** is one of the leading revenue-generating product categories.
- **Watches & Gifts** and **Bed, Bath & Table** are also major revenue contributors.
- **Credit cards** are the dominant payment method.
- Customer reviews are strongly concentrated around **4 and 5-star ratings**.
- The average customer rating is approximately **4.09 / 5**.
- Repeat customers represent only a small portion of the overall customer base, highlighting a significant customer retention opportunity.


## 📊 Power BI Dashboard

The Power BI dashboard provides an interactive view of:

- Overall sales and revenue KPIs
- Monthly revenue trends
- Monthly order trends
- Revenue by product category
- Top products by revenue
- Customer retention
- Payment method analysis
- Customer review distribution
- Delivery performance
- On-time vs late orders
- Average delivery days

## Getting Started

1. Clone the repository and inspect the supplied files in `data/`.
2. Create a MySQL database and import the required Olist dataset tables.
3. Review and execute the SQL scripts in the `SQl/` folder in the documented analysis order.
4. Open the Power BI report in `Power BI/` with Power BI Desktop and update the data-source connection if needed.
5. Use the screenshots in `Screenshots/` to preview the dashboard pages.

The reported totals and percentages are project analysis outputs. Recalculate them against the included dataset and SQL logic if you modify the source data or filters.

---

## 📊 Dashboard Preview


### Executive Summary

![Executive Summary](Screenshots/Executive%20Summary.png)


### Sales & Revenue

![Sales & Revenue](Screenshots/Sales%20%26%20Revenue.png)


### Product & Category Analysis

![Product & Category Analysis](Screenshots/Product%20%26%20Category%20Analysis.png)


### Customer Analysis

![Customer Analysis](Screenshots/Customer%20Analysis.png)


### Delivery & Operations

![Delivery & Operations](Screenshots/Delivery%20%26%20Operations.png)


### Payments & Reviews

![Payments & Reviews](Screenshots/Payments%20%26%20Reviews.png)


## 💡 Business Insights

### 1. Customer Retention

The low proportion of repeat customers indicates that customer retention is a major business opportunity.


### 2. Product & Category Performance

A small number of product categories contribute significantly to overall revenue.


### 3. Delivery Performance

The dashboard shows strong overall on-time delivery performance, but late orders still represent a meaningful operational issue.


### 4. Payment Methods

Credit cards represent the dominant payment method among customers.


### 5. Customer Reviews

Customer ratings are generally positive, with a large proportion of reviews receiving 4 or 5 stars.

## 🚀 Business Recommendations

- Increase customer retention through loyalty and personalized marketing programs.
- Focus on high-revenue product categories.
- Improve delivery performance in regions and sellers with recurring delays.
- Monitor late orders and identify operational bottlenecks.
- Maintain strong customer service to preserve high review scores.
- Use customer and transaction data to develop targeted marketing campaigns.
- Analyze repeat-purchase behavior to increase customer lifetime value.

## 📁 Project Files

The repository contains:

- SQL scripts for data validation and business analysis.
- Cleaned E-Commerce datasets.
- Power BI dashboard.
- Dashboard screenshots.
- Supporting analysis files.
- README documentation.

## 👤 Author

**Syed Mohammed Saad**

E-Commerce Sales Analytics | SQL | Power BI | Data Analytics