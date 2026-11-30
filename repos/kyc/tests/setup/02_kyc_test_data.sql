-- KYC test fixture 2: the data the feature tests read - a party with two RFIs (security_test.sql). (The closed / open cases
-- come from kyc_flow_test.sql, fixture 3.) They run here, before the feature tests (the shared runner runs the feature tests
-- first); they also run again as tests. One file per fixture: each of the scripts ends with EXIT, which ends this session, so a
-- second script included after it would never run (KYC 111: kyc_flow_test.sql did not run here before, on a fresh database).
set serveroutput on size unlimited feedback off
@@../security_test.sql
