# NYC Transportation Analytics: Data Warehousing Project

**CIS 9440 – Data Warehousing | Baruch College**  
**Author:** Megan Alicea  
**Technology Stack:** Google BigQuery, dbt Cloud, SQL, GitHub

## Project Overview

This project develops a cloud-based data warehouse using two New York City public datasets:

1. **NYC 311 Department of Transportation Requests** – service requests related to transportation infrastructure.
2. **NYC Motor Vehicle Collisions** – reported motor vehicle collision records across New York City.

The goal is to transform raw public data into structured, analytics-ready dimensional data marts. The warehouse supports analysis of transportation infrastructure requests, collision patterns, contributing factors, geographic trends, and time-based activity.

## Technology Stack

- **Google BigQuery:** Cloud data storage and warehouse environment.
- **dbt Cloud:** SQL-based data transformation, modeling, and dependency management.
- **SQL:** Data cleaning, transformation, dimensional modeling, and validation.
- **GitHub:** Version control and project documentation.

## Data Warehouse Architecture

The project follows a three-layer ELT architecture:

| Layer | BigQuery Dataset | Purpose |
|---|---|---|
| Raw | `nyc_project_raw_data` | Stores the original source datasets. |
| Staging | `nyc_homework_staging` | Cleans, standardizes, and prepares source data. |
| Warehouse | `nyc_homework_warehouse_marts` | Contains the final fact and dimension models for analytics. |

### ELT Workflow

1. **Extract:** Load NYC 311 and motor vehicle collision datasets into BigQuery.
2. **Load:** Store source data in the raw dataset.
3. **Transform:** Use dbt to clean and standardize the source data into staging models.
4. **Model:** Build fact and dimension tables in the warehouse layer.
5. **Validate:** Run SQL checks to verify record uniqueness, dimensional relationships, and data quality.

## Dimensional Data Models

The warehouse contains two data marts supported by five distinct dimension tables. The date and geography dimensions are shared across both marts.

### Data Mart 1: Transportation Infrastructure Requests

This data mart focuses on NYC 311 transportation-related service requests.

**Fact Table**

- **`fct_dot_311_requests`:** Stores individual 311 requests at a grain of one row per unique request. Includes date, geographic, complaint, and request-status keys alongside relevant source attributes.

**Dimension Tables**

- **`dim_date`:** Provides a shared calendar dimension used by both fact tables for time-based analysis.
- **`dim_geography`:** Combines distinct borough and ZIP code combinations from both datasets to provide a shared geography dimension.
- **`dim_complaint_type`:** Organizes distinct 311 complaint types and descriptors and assigns a complaint category.
- **`dim_request_status`:** Identifies distinct 311 request status values, allowing requests to be analyzed by their status.

### Data Mart 2: Motor Vehicle Collisions

This data mart focuses on NYC motor vehicle collision records and their associated contributing factors.

**Fact Table**

- **`fct_motor_vehicle_collisions`:** Stores individual collision records at a grain of one row per unique collision. Includes collision dates, geography, injury and fatality measures, contributing factors, and vehicle information.

**Dimension Tables**

- **`dim_date`:** Shared calendar dimension for analyzing collision activity over time.
- **`dim_geography`:** Shared geographic dimension for analyzing collision patterns by borough and ZIP code.
- **`dim_contributing_factor`:** Consolidates distinct contributing factors from the collision dataset. The fact table references this dimension through two roles: Factor 1 and Factor 2.

## dbt Project Structure

The project uses dbt models to organize transformations from staging into the final warehouse.

```text
models/
└── project_work/
    ├── staging/
    │   ├── stg_nyc_311_dot.sql
    │   └── stg_nyc_motor_vehicle_collisions.sql
    │
    └── marts/
        ├── conformed/
        │   ├── dim_date.sql
        │   └── dim_geography.sql
        │
        ├── dot_311/
        │   ├── dim_complaint_type.sql
        │   ├── dim_request_status.sql
        │   └── fct_dot_311_requests.sql
        │
        └── second_data_source/
            ├── dim_contributing_factor.sql
            └── fct_motor_vehicle_collisions.sql
```

## Data Quality and Validation

Data quality checks were performed to confirm that the warehouse models preserve source records and maintain the intended fact-table grain.

### Fact Table Validation

| Fact Table | Total Records | Unique Records |
|---|---:|---:|
| `fct_dot_311_requests` | 1,465,201 | 1,465,201 |
| `fct_motor_vehicle_collisions` | 658,017 | 658,017 |
| **Combined** | **2,123,218** | **2,123,218** |

### Dimensional Relationship Validation

- All 311 requests successfully matched to their complaint-type and request-status dimensions.
- All populated collision contributing-factor values successfully matched to the contributing-factor dimension.
- Missing contributing-factor values were retained using the unknown dimension key (`-1`).
- Missing collision geography was retained using the unknown geography key (`-1`).
- Date and geography relationships were validated across both fact tables.
- Duplicate collision records were handled during staging to maintain one row per unique collision.

### Collision Contributing-Factor Validation

| Validation | Records |
|---|---:|
| Total collisions | 658,017 |
| Missing Factor 1 | 3,755 |
| Missing Factor 2 | 150,209 |
| Unmatched Factor 1 values | 0 |
| Unmatched Factor 2 values | 0 |

Missing source values were retained rather than removed, preserving the completeness of the collision fact table.

## Reproducibility

The project can be reproduced using access to the source datasets, a Google Cloud project with BigQuery enabled, and a configured dbt Cloud environment.

### Prerequisites

- Google Cloud account and BigQuery access.
- dbt Cloud account connected to the BigQuery project.
- Access to the raw source datasets.
- GitHub access to this repository.

### Reproduction Steps

1. Clone the repository:

   ```bash
   git clone https://github.com/megcalicea/nyc-analytics-project-malicea.git
   ```

2. Configure the dbt Cloud connection to the appropriate BigQuery project and datasets.

3. Ensure the raw source tables are available:

   - `source_nyc_311_dot`
   - `source_nyc_vehicle_collisions`

4. Run the dbt models:

   ```bash
   dbt run
   ```

5. Execute tests and validations:

   ```bash
   dbt test
   ```

6. To build models and execute configured tests together:

   ```bash
   dbt build
   ```

7. Review the resulting fact tables, dimension tables, and dbt lineage graph in BigQuery and dbt Cloud.

**Note:** The BigQuery project and dataset configuration must be adjusted to match the environment in which the project is reproduced.

## Project Deliverables

- Raw, staging, and warehouse BigQuery datasets.
- dbt staging and dimensional transformation models.
- Two completed analytical data marts.
- Fact and dimension table relationships.
- Data quality and validation queries.
- dbt lineage documentation.
- ELT process documentation.

## Repository

[GitHub – NYC Analytics Project](https://github.com/megcalicea/nyc-analytics-project-malicea)

---

*Developed as part of CIS 9440 – Data Warehousing at Baruch College.*
