# Queens Eats Analytics

An end-to-end ELT pipeline analyzing NYC restaurant health inspection data for Queens, built with Python, Supabase, and dbt Core.

## Analytical Question

> *Which Queens restaurants and cuisines consistently maintain top health grades, and what violation patterns are most common by cuisine type?*

---

## Tech Stack

| Ingestion | Python, pandas, requests |
| Warehouse | PostgreSQL |
| Transformation | dbt Core |
| Source | NYC Open Data — DOHMH Restaurant Inspection Results |

---

## Pipeline Architecture

```
NYC Open Data API
      ↓
  ingest.py (Python)
      ↓
raw_restaurant_inspections (Supabase)
      ↓
stg_restaurant_inspections (dbt staging)
      ↓
int_restaurant_grades_summary (dbt intermediate)
      ↓
dim_restaurants + fcts_inspections (dbt mart)
```

---

## Data Source

**DOHMH New York City Restaurant Inspection Results**
NYC Open Data — [View Dataset](https://data.cityofnewyork.us/Health/DOHMH-New-York-City-Restaurant-Inspection-Results/43nn-pn8j)

- Scope: Queens restaurants, last 2 years
- ~47,000 raw inspection records
- Updated regularly by NYC Department of Health

---

## Data Models

### Staging
**`stg_restaurant_inspections`**
Cleans and renames raw inspection data. Casts date fields, selects relevant columns.
Grain: One row per `restaurant_id` + `inspection_date` + `violation_code`.

### Intermediate
**`int_restaurant_grades_summary`**
Aggregates violations to one row per inspection, then ranks to surface the most recent graded inspection per restaurant. Excludes ungraded (N) and null grade records.
Grain: One row per `restaurant_id` (most recent graded inspection).

### Mart
**`dim_restaurants`**
Dimension table with one row per unique restaurant. Contains descriptive attributes — name, borough, cuisine.

**`fcts_inspections`**
Fact table with one row per restaurant's most recent graded inspection. Includes grade category labels, violation summaries, and days since last inspection.

---

## Data Quality & Testing

15+ dbt tests across all models including:

- `not_null` on all primary and key metric columns
- `unique` on `restaurant_id` in `dim_restaurants`
- `accepted_values` on `most_recent_grade` in `fcts_inspections`
- Source freshness monitoring on `raw_restaurant_inspections`

---

## Project Structure

```
queens_eats/
├── models/
│   ├── stg/
│   │   ├── stg_restaurant_inspections.sql
│   │   ├── stg_restaurant_inspections.yml
│   │   └── sources.yml
│   ├── int/
│   │   ├── int_restaurant_grades_summary.sql
│   │   └── int_restaurant_grades_summary.yml
│   └── mart/
│       ├── dim_restaurants.sql
│       ├── dim_restaurants.yml
│       ├── fcts_inspections.sql
│       └── fcts_inspections.yml
├── ingest.py
├── dbt_project.yml
└── README.md
```

---

## How to Run

### 1. Set up environment

```bash
pip install -r requirements.txt
```

Create a `.env` file in the project root:
```
DB_HOST=your_host
DB_NAME=postgres
DB_USER=your_user
DB_PASSWORD=your_password
DB_PORT=5432
```

### 2. Run ingestion

```bash
python ingest.py
```

Pulls Queens restaurant inspection data from the NYC Open Data API and loads it into Supabase as `raw_restaurant_inspections`.

### 3. Run dbt

```bash
dbt deps
dbt build
```

`dbt build` runs all models and tests in dependency order.

### 4. Check source freshness

```bash
dbt source freshness
```

### 5. View documentation

```bash
dbt docs generate
dbt docs serve
```

---

## Notes

- Grades `N` (Not Yet Graded) and `NULL` are excluded from the mart layer — analysis focuses on restaurants with formal letter grades (A, B, C) or pending grades (Z, P)
- `loaded_at` timestamp added at ingestion to support source freshness monitoring
- Re-running `ingest.py` will replace the raw table — for incremental loading, `if_exists="append"` with deduplication logic would be used in a production setting


## Future Improvements
- Add surrogate key using dbt_utils.generate_surrogate_key
- Introduce custom macros for text standardization
- Incremental loading strategy for raw table