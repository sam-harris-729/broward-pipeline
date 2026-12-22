import logging
from pathlib import Path
import boto3 
from my_secrets import AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY

log = logging.getLogger(__name__)
BUCKET = "sam-harris-broward-pipeline372"
REGION =  "us-east-2"

def upload_raw(raw_date):
    s3 = boto3.client(
        "s3",
        region_name=REGION,
        aws_access_key_id=AWS_ACCESS_KEY_ID,
        aws_secret_access_key=AWS_SECRET_ACCESS_KEY,
    )
    for path in Path(f"data/raw/{raw_date}").glob("*.csv"):
        key = f"raw/{raw_date}/{path.name}"
        s3.upload_file(str(path), BUCKET, key)
        log.info(f"Uploaded {path.name} to s3://{BUCKET}/{key}")
if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    upload_raw("2026-12-22")
