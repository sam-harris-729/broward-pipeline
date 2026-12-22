import logging
log = logging.getLogger(__name__)

def check_licenses(df):
    errors = []

    key = ["occupation_code", "license_number", "licensee_name"]
    dupes = df.duplicated(subset=key).sum()

    if dupes > 0:
        errors.append(f"{dupes} duplicate license numbers")

    blanks = df["city"].isna().sum() + (df["city"] == "").sum()
    if blanks > 0:
        errors.append(f"{blanks} rows with blank city")

    allowed = {"general", "roofing", "ac", "plumbing"}
    bad = set(df["trade"]) - allowed
    if bad:
        errors.append(f"unexpected trades: {bad}")

    if not 4000 <= len(df) <= 9000:
        errors.append(f"row count {len(df)} outside normal range")

    if errors:
        raise ValueError("Data quality failed: " + "; ".join(errors))
    log.info(f"All checks passed ({len(df)} rows)")

