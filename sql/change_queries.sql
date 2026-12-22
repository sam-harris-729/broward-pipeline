-- New licenses: in the newer snapshot, not in the older one
SELECT n.trade, n.city, n.licensee_name, n.license_number
FROM license_snapshots n
LEFT JOIN license_snapshots o
  ON  o.load_date       = '2026-12-20'
  AND o.occupation_code = n.occupation_code
  AND o.license_number  = n.license_number
  AND o.licensee_name   = n.licensee_name
WHERE n.load_date = '2026-12-22'
  AND o.license_number IS NULL;


-- Lapsed licenses: in the older snapshots, not in the newer one
SELECT o.trade, o.city, o.licensee_name, o.license_number
FROM license_snapshots o
LEFT JOIN license_snapshots n
  ON  n.load_date       = '2026-12-22'
  AND n.occupation_code = o.occupation_code
  AND n.license_number  = o.license_number
  AND n.licensee_name   = o.licensee_name
WHERE o.load_date = '2026-12-20'
  AND n.license_number IS NULL;