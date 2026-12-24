select count(*) as n 
from {{ ref('licenses_clean') }}
having count(*) not between 4000 and 9000