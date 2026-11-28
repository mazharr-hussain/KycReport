-- KYC test fixture 2: the data the feature tests read - a party with two RFIs (security_test.sql) and closed / open
-- cases (kyc_flow_test.sql). They used to run before the other tests in the local order (tests/run_all.sh); the shared
-- runner runs the feature tests first, so they run here, before everything else. (They also run again as tests.)
set serveroutput on size unlimited feedback off
@@../security_test.sql
@@../kyc_flow_test.sql
