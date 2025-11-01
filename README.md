# E-Commerce Data Pipeline (Azure ADF + Databricks + ADLS + Synapse)

##  Overview

This project demonstrates an end-to-end data engineering pipeline for an e-commerce dataset built entirely on Azure Cloud.
It automates the ingestion, transformation, and storage of data across the Bronze–Silver–Gold layers using **Azure Data Factory (ADF)**, **Azure Databricks**, and **Azure Data Lake Storage (ADLS)**, and connects the curated data to **Azure Synapse Analytics** for querying and dashboarding.

---

##  Architecture Summary

![Project Architecture](./Data%20Architecture.png)

### **Data Flow**

1. **Landing Zone 1 (ADLS)**

   * Raw CSVs are uploaded manually into the *landing-zone-1* container.
   * Acts as the initial entry point for raw e-commerce data (Users, Sellers, Buyers, Countries).

2. **Azure Data Factory (ADF)**

   * Detects new file uploads in Landing Zone 1 through a storage event trigger.
   * Converts CSVs to Parquet format and stores them in Landing Zone 2 (`to_processed_user_data` folder).

3. **Landing Zone 2 (ADLS)**

   * Organized into subfolders:

     ```
     landing-zone-2/
       └── users-raw-2/
           ├── to_processed_user_data/
           ├── processed_user_data/
     ```
   * Serves as the staging area for all transformation pipelines.

4. **Azure Databricks + Apache Spark** 
   * When a new Parquet file arrives, it automatically launches the Databricks pipeline that executes the Bronze → Silver → Gold transformations.

   * Handles all transformation logic across three layers:

     * **Bronze:** Ingests Parquet data from Landing Zone 2, performs schema/type standardization, and stores in Delta format.
     * **Silver:** Cleans, enriches, and standardizes Bronze data, applying business logic.
     * **Gold:** Joins and aggregates across domains into a unified, analytics-ready table.

5. **Move Operation**

   * After successful Gold layer completion, ADF automatically moves the processed Parquet file
     from `/to_processed_user_data/` → `/processed_user_data/` and deletes the original.

6. **ADLS (Delta Lake)**

   * Stores the final Gold table back in Delta format as the single source of truth.

7. **Azure Synapse Analytics**

   * Connects to ADLS (Gold data) for large-scale querying, modeling, and dashboard integration.

---

##  Technologies Used

| Category                    | Tools                           |
| --------------------------- | ------------------------------- |
| Data Storage                | Azure Data Lake Storage Gen2    |
| Data Orchestration          | Azure Data Factory (ADF)        |
| Processing & Transformation | Azure Databricks / Apache Spark |
| Data Format                 | CSV → Parquet → Delta           |
| Analytics                   | Azure Synapse Analytics         |
| Version Control             | GitHub                          |
| Language                    | PySpark (Python)                |

---

##  Pipeline Automation

* **ADF Trigger:**
  Monitors the `landing-zone-1/users-raw-1/` folder.
  On new file upload → executes pipeline → converts CSV to Parquet → stores in `landing-zone-2/users-raw-2/to_processed_user_data/`.

* **Databricks Automation Pipeline:**
  A storage event trigger in ADF listens to the `to_processed_user_data` folder. When a new Parquet file arrives, it automatically launches the Databricks pipeline that executes the Bronze → Silver → Gold transformations.
* **File Management:**
  Copy Data activity in ADF moves files to `/processed_user_data/` and deletes them from `/to_processed_user_data/`.


---

##  Key Implementation Notes

* **Append vs Overwrite:**
  The Users table in Bronze uses `mode("append")` to add new data incrementally.
  Sellers, Buyers, and Countries transform only when their respective new files are detected.
* **Delta Format:**
  All layers are stored as Delta tables in `/mnt/delta/tables/{bronze|silver|gold}/`.
* **Triggers & Automation:**
  Event-based triggers automate both ingestion and Databricks execution with no manual runs needed.

---

##  Outputs

* **Gold Table (`comprehensive_user_table`):**
  Unified dataset combining user, buyer, seller, and country metrics.
  Columns include:

  ```
  Country | Users_productsSold | Users_productsWished | ... | Sellers_MeanProductsListed
  ```
* **Stored in ADLS Delta format** for Synapse & Power BI consumption.

---

##  Learning Outcomes

1. Understanding the end-to-end data flow from ingestion to analytics using Azure ADF, ADLS, Databricks, and Synapse.
2. Implementing event-based automation with ADF triggers for seamless orchestration of data pipelines.
3. Designing a multi-layered Delta Lake architecture (Bronze–Silver–Gold) for scalable and incremental data processing.
4. Writing and scheduling PySpark notebooks in Azure Databricks for transformation and enrichment.
5. Learning to manage data lifecycle through structured folder organization and automated file movement.
6. Integrating Azure Synapse for querying Delta tables.

---
## Contacts

If you’re also exploring data engineering or cloud projects — I’d love to connect!
