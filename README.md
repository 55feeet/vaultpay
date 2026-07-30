# Vaultpay

## 1. Overview

This project implements a near real-time data pipeline that ingests operational data from PostgreSQL, synchronizes it into ClickHouse, and transforms it into analytics-ready tables.

The entire solution is containerized with Docker Compose and uses checkpoint-based incremental polling to continuously process newly inserted records.

---

## 2. Tech Stack

| Component | Technology |
|-----------|------------|
| OLTP | PostgreSQL |
| OLAP | ClickHouse |
| Pipeline | Python |
| Dashboard | Metabase |
| Containerization | Docker Compose |

---

## 3. Project Structure

```text
vaultpay/
├── docker-compose.yml
├── README.md
├── schema/
│   ├── oltp/
│   └── olap/
├── pipeline/
│   ├── loader.py
│   ├── scheduler.py
│   ├── sync.py
│   ├── transform.py
│   ├── checkpoints/
│   ├── parsers/
│   └── sql/
├── screenshots/
└── data/
```

---

## 4. Running the Project

### Prerequisites

- Docker Desktop
- Docker Compose

### Start the Services

```bash
docker compose up --build
```

This starts:

- PostgreSQL
- ClickHouse
- Metabase
- Pipeline scheduler

The scheduler runs two background workers:

- **Sync Worker**: incrementally synchronizes PostgreSQL → ClickHouse Raw
- **Transform Worker**: builds analytics-ready tables in ClickHouse Base

Both workers continuously process new records using checkpoint-based incremental polling.

### Seed Sample Data (One-Time)

```bash
docker exec vaultpay-pipeline python loader.py
```

The loader imports the provided JSON files into PostgreSQL.

> This step exists only for the take-home project. In production, PostgreSQL would already contain operational data.

---

# 5. Architecture

## High-Level Architecture

```text
JSON Files
    │
    ▼
loader.py (one-time)
    │
    ▼
PostgreSQL (OLTP)
    │
    │ Incremental polling
    ▼
sync.py
    │
    ▼
ClickHouse Raw
    │
    │
    ▼
transform.py / Materialized Views
    │
    ▼
ClickHouse Base
    │
    ▼
Metabase
```

---

## Pipeline Components

| Component | Responsibility |
|-----------|----------------|
| **PostgreSQL** | Operational source database |
| **loader.py** | One-time JSON importer |
| **sync.py** | Incrementally syncs PostgreSQL → ClickHouse Raw |
| **ClickHouse Raw** | Landing layer mirroring PostgreSQL |
| **Materialized Views** | Simple 1:1 transformations |
| **transform.py** | Business transformations and data harmonization |
| **ClickHouse Base** | Analytics-ready tables |
| **scheduler.py** | Runs sync and transform workers |
| **Metabase** | Dashboards |

---

## 6. Design Decisions

### PostgreSQL + ClickHouse

The architecture separates transactional and analytical workloads.

1. **PostgreSQL** stores operational data
2. **ClickHouse Raw** ingestion landing zone from PostgreSQL
3. **ClickHouse Base** stores analytics-ready tables for reporting

- Using ClickHouse prevents analytical queries from impacting OLTP performance
- ClickHouse has built in deduplication engine (ReplacingMergeTree) that handles background deduplication automatically, allowing our ingestion layer to append raw batch data without running & complex `UPDATE` statements

---

### Incremental Polling

Instead of CDC (e.g. Debezium), the pipeline uses timestamp-based checkpoint polling.

#### Why Polling was Chosen (Trade-offs & Constraints)
* **Time Constraint:** given the **3-day development window** for this evaluation, implementing polling allowed focusing on core data modeling, transformation logic, and dashboard delivery without spending limited time on heavy CDC orchestration
* **Minimal Infrastructure Overhead:** polling runs lightweight Python workers without requiring additional infrastructure like Kafka, Kafka Connect, or ZooKeeper
* **Sufficient for Scope:** it reliably provides near real-time synchronization that meets all business requirements for this project

#### Production Realities (Acknowledged Weaknesses)
While polling works well for this assignment, in a large-scale production environment, CDC would be preferred because polling has known limitations:
* **Hard Deletes:** it can't detect hard-deleted data from source, requiring manual update on ClickHouse
* **Database Load:** as data grows, running queries continuously creates unnecessary CPU, I/O, and lock contention on production OLTP even when there's no new data

---

### Separate Sync and Transform Stages

The pipeline is divided into two independent stages:

1. **Sync**: PostgreSQL → ClickHouse Raw Layer
2. **Transform**: ClickHouse Raw Layer → ClickHouse Base Layer

This keeps ingestion isolated from business logic and allows each stage to evolve independently.

---

### Materialized Views + Python

Two transformation strategies are used.

**Materialized Views**

Used for simple 1:1 transformations such as:

- QRIS
- Custody
- Swap

**Transform using Python**

Used for more complex transformations requiring joins and business rules (e.g. combining PG1 and PG2 transactions).

---

### ReplacingMergeTree

Analytics tables (in Base Layer) use `ReplacingMergeTree` to provide eventual deduplication while preserving efficient analytical performance.

Duplicates are intentionally allowed in the Raw layer and resolved in the Base layer.

---

### Checkpoint Processing

Both sync and transform workers maintain independent checkpoint files:

- `sync_watermarks.json`
- `transform_watermarks.json`

This enables incremental processing while preventing checkpoint conflicts.
> Note 1: In this project, each sync and transform is performed sequentially for each table. If each table sync/transformation is done individually, they will have their own checkpoint files to prevent checkpoint write conflicts. 

> Note 2: In production I would save checkpoint files in a cloud storage instead of repository. 
---

### Dockerized Deployment

The entire pipeline is containerized using Docker Compose, allowing the complete environment to be started with a single command.

---

## 7. Dashboard

Dashboard screenshots are available in the `screenshots/` directory or access `http://localhost:3000`

---

## 8. Assumptions & Limitations

Current implementation intentionally favors simplicity while remaining extensible.

| Area | Current Implementation | Production Improvement |
|------|------------------------|------------------------|
| Data Sync | Incremental polling | CDC (Debezium) |
| Checkpoints | Local JSON files | Shared metadata store (S3/Redis/PostgreSQL) |
| Retry | Retry on next polling cycle | Retry policy + DLQ |
| Schema Changes | Manual | Automated schema evolution |
| Validation | Basic parsing | Data quality framework |
| Monitoring | Manual | Prometheus + Grafana |
| Testing | Manual validation | Unit, integration, and performance tests |

---

# Bonus Questions

### 1. What if we want to add or delete OLTP columns? How should that change be handled in the OLAP and in Metabase?

**In this project, it will be done manually**

**Adding a column**

1. Update PostgreSQL
2. Update ClickHouse Raw
3. Update transformation logic if needed
4. Refresh Metabase metadata
5. Update dashboards if required

**Removing a column**

1. Verify downstream dependencies
2. Update transformation logic
3. Update dashboards
4. Remove the column from ClickHouse
5. Refresh Metabase metadata

---

### 2. How do you handle missing data? A record exists in the OLTP but is missing in the OLAP.

We can build monitoring and alerting for synchronization lag by periodically comparing counts or business keys
between PostgreSQL and ClickHouse. If the system detected any missing data, we should backfill the data by 
replaying data from a checkpoint prior to the missing window.

---

### 3. How do you handle duplicate data? A record exists once in the OLTP but appears twice in the OLAP. Is this even possible? How would you prevent or resolve it?

Yes, it’s completely possible to have duplicate data in the OLAP even if the OLTP only has a single record. This usually happens when the polling worker retries after a partial failure or when a checkpoint gets rolled back.

This is exactly why this project uses a two-layer architecture in ClickHouse:

- Raw Layer: Acts as an ingestion landing zone from PostgreSQL. Since we’re using timestamp-based batch polling with Python workers, duplicate records in the Raw layer are expected and allowed so we retain full ingestion lineage.

- Base Layer: This is where deduplication actually happens. We use ClickHouse's ReplacingMergeTree engine, which handles deduplication on the business primary key during background merges and query executions.

This setup ensures that even if our ingestion worker pushes a record twice, our analytics layer always serves a clean, deduplicated view without blocking the ingestion pipeline.

---

### 4. Internal users want to query data using plain English instead of SQL. How would you enable this?

We could use LLM interface to help user query data using plain English.

Typical flow:

*LLM has schema and business context*
1. User submits a question
2. LLM generates SQL
3. SQL is validated
4. Query executes against ClickHouse
5. Results are returned

Safety measures should include:
- read-only SQL
- SQL validation
- role-based access control
- query auditing
