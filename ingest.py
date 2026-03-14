import requests
import datetime
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv
import os
from urllib.parse import quote_plus

#load enviornment variables from .env file
load_dotenv()

#DB connections
DB_HOST = os.getenv("DB_HOST")
DB_NAME = os.getenv("DB_NAME")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_PORT = os.getenv("DB_PORT")

# Build connection string to supabase
engine = create_engine(
    f"postgresql://{DB_USER}:{quote_plus(DB_PASSWORD)}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# NYC Open Data API endpoint
API_URL = "https://data.cityofnewyork.us/resource/43nn-pn8j.json"

# Fields
FIELDS = "camis,dba,boro,cuisine_description,inspection_date,action,violation_code,violation_description,grade,grade_date,inspection_type,latitude,longitude"

# Paginated chunks
LIMIT = 1000
OFFSET = 0
all_records = []

print("Starting data pull from NYC Open Data...")

try:
    while True:
        params = {
            "$select": FIELDS,
            "$where": "boro='Queens' AND inspection_date >= '2024-03-01T00:00:00'",
            "$limit": LIMIT,
            "$offset": OFFSET
        }

        response = requests.get(API_URL, params=params)

        response.raise_for_status()

        data = response.json()

        if not data:
            break

        all_records.extend(data)
        OFFSET += LIMIT
        print(f"Pulled {len(all_records)} records so far...")

except requests.exceptions.HTTPError as e:
    print(f"API request failed with HTTP error {e}")
    exit(1)
except requests.exceptions.ConnectionError:
    print(f"Failed to connect to NYC Open Data API...")
    exit(1)
except Exception as e:
    print(f"Unexpected error during data pull: {e}")
    exit(1)

print(f"Total records pulled: {len(all_records)}")

df = pd.DataFrame(all_records)

#adding load date
df['loaded_at']  = datetime.datetime.utcnow()

print(df.head())

print("Loading into Supabase...")

try:
    df.to_sql(
        "raw_restaurant_inspections",
        engine,
        if_exists="replace",
        index=False,
        schema="public"
    )
    print("-- raw_restaurants_inspection table loaded succesfully!")

except Exception as e:
    print(f"Failed to write to Supabase! {e}")
    exit(1)