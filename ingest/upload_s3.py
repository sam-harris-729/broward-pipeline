import logging
from pathlib import Path
import boto3 
import os

try:
    import my_secrets  
    os.environ.setdefault("AWS_ACCESS_KEY_ID", my_secrets.AWS_ACCESS_KEY_ID)
    os.environ.setdefault("AWS_SECRET_ACCESS_KEY", my_secrets.AWS_SECRET_ACCESS_KEY)
except ImportError:
    print("my_secrets.py not found, using environment variables",flush=True)

log = logging.getLogger(__name__)
BUCKET = "sam-harris-broward-pipeline372"
REGION =  "us-east-2"

def upload_raw(raw_date):
        s3 = boto3.client("s3", region_name=REGION)
        for path in Path(f"data/raw/{raw_date}").glob("*.csv"):
            key = f"raw/{raw_date}/{path.name}"
            s3.upload_file(str(path), BUCKET, key)
            log.info(f"Uploaded {path.name} to s3://{BUCKET}/{key}")
if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    upload_raw("2026-12-22")
