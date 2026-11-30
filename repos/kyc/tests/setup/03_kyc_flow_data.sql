-- KYC test fixture 3: the closed and open cases the feature tests read (kyc_flow_test.sql: a request through the intake, Assign,
-- investigation and both approval levels). Runs before the feature tests (the shared runner runs the feature tests first);
-- it also runs again as a test. Its own file because kyc_flow_test.sql ends with EXIT (see fixture 2).
set serveroutput on size unlimited feedback off
@@../kyc_flow_test.sql
