--------------------------------------------------------------------------------
-- 18n Intake questions (release 111, I-123, #314). KYC only (XXCUS); install and every upgrade.
--   The screening questions of the request screen are replaced by the five business questions (staging PDF, I-007 / #142),
--   each answer with its points, in both requester questionnaires (CORPORATE and INDIVIDUAL):
--     1 Country Where Contract will be Provided, 2 Third Party Type / Geographic Origin and Ownership Structure, 3 Third Party Business
--     Relationship Type, 4 Contractual Financial Exposure, 5 Related Party Relationship Disclosure.
--   The rule is the existing intake rule: a total score of 8 or more = KYC required, 7 or less = KYC not required
--   (the questionnaire's low risk max score = 7; no gate questions). Risk tiers on the case: Low from 0, Medium from 9,
--   High from 17. Administrators change the questions, points and tiers on pages 160-162 and 167 afterwards.
--   The previous questions are switched off (a database that was purged by hand has none left); requests not yet
--   submitted get the new questions to answer. Submitted requests keep their answers.
-- Idempotent: each question is added only when missing; the questionnaire and tier settings are set with the first
-- question and only while the tiers still hold the earlier values (an administrator's changes are kept).
--------------------------------------------------------------------------------
declare
    type t_text is table of varchar2(240) index by pls_integer;
    l_q      number;
    l_count  pls_integer;
    l_first  boolean;

    procedure answer(p_seq in number, p_label in varchar2, p_points in number) is
    begin
        insert into xxcmp_answer_options (question_id, answer_label, risk_points, critical_flag, waiver_qualifying_flag,
                                          display_sequence, approval_status)
        values (l_q, p_label, p_points, 'N', 'N', p_seq, 'APPROVED');
    end answer;

    procedure question(p_code in varchar2, p_seq in number, p_text in varchar2) is
    begin
        select count(*) into l_count from xxcmp_questions where questionnaire_code = p_code and question_text = p_text;
        if l_count = 0 then
            insert into xxcmp_questions (questionnaire_code, question_text, answer_type, gate_question_flag, required_flag,
                                         display_sequence, section_name)
            values (p_code, p_text, 'SINGLE_SELECT', 'N', 'Y', p_seq, 'Risk Screening')
            returning question_id into l_q;
        else
            l_q := null;
        end if;
    end question;

    procedure five(p_code in varchar2) is
    begin
        question(p_code, 10, 'Country Where Contract will be Provided');
        if l_q is not null then
            answer(10, 'Qatar', 1);
            answer(20, 'Outside Qatar', 2);
        end if;
        question(p_code, 20, 'Third Party Type / Geographic Origin and Ownership Structure');
        if l_q is not null then
            answer(10, 'Qatari Fully-Owned Legal Entity', 1);
            answer(20, 'Qatari Majority-Owned Legal Entity (>50%)', 2);
            answer(30, 'Qatari Minority-Owned Legal Entity (<=50%)', 3);
            answer(40, 'Non-Qatari / Foreign-Owned Legal Entity', 4);
            answer(50, 'Qatari Natural Person', 1);
            answer(60, 'Non-Qatari / Foreign Natural Person', 3);
        end if;
        question(p_code, 30, 'Third Party Business Relationship Type');
        if l_q is not null then
            answer(10, 'Asset Buyers', 4);
            answer(20, 'Commercial Tenants', 3);
            answer(30, 'Residential Tenants', 2);
            answer(40, 'Manpower Suppliers / Agency Service Providers', 2);
            answer(50, 'Goods Suppliers / Contractors', 2);
            answer(60, 'QD Customers for Commodities and/or Services', 1);
            answer(70, 'JV Partners / Investors', 4);
            answer(80, 'Consultants / Legal Advisors', 3);
        end if;
        question(p_code, 40, 'Contractual Financial Exposure (contract value in QAR or equivalent foreign currency)');
        if l_q is not null then
            answer(10, 'Below QAR 50,000', 0);
            answer(20, 'QAR 50,000 to QAR 500,000', 1);
            answer(30, 'Above QAR 500,000 to QAR 1,000,000', 2);
            answer(40, 'Above QAR 1,000,000 to QAR 10,000,000', 3);
            answer(50, 'Above QAR 10,000,000', 4);
            answer(60, 'Unknown / Not Yet Determined', 8);
        end if;
        question(p_code, 50, 'Has a positive related-party relationship been disclosed?');
        if l_q is not null then
            answer(10, 'Yes', 8);
            answer(20, 'No', 0);
            answer(30, 'Prefer Not to Disclose', 8);
        end if;
    end five;
begin
    xxfnd_util_pkg.set_install_mode(true);
    -- the first new question of the questionnaire marks a first run: its settings are set then
    for c in (select questionnaire_code from xxcmp_questionnaires
               where questionnaire_code in ('CORPORATE', 'INDIVIDUAL') and audience = 'REQUESTER') loop
        select count(*) into l_count from xxcmp_questions
         where questionnaire_code = c.questionnaire_code and question_text = 'Country Where Contract will be Provided';
        l_first := l_count = 0;
        five(c.questionnaire_code);
        if l_first then
            -- the previous screening questions are switched off
            update xxcmp_questions
               set enabled_flag = 'N'
             where questionnaire_code = c.questionnaire_code
               and question_text in (
                   'Is the counterparty listed on a regulated stock exchange, or a government entity?',
                   'Risk of the country of incorporation',
                   'Expected annual transaction volume',
                   'Business counterparty ownership structure type',
                   'Is any owner, director or signatory a politically exposed person?',
                   'Is the business cash-intensive?',
                   'Is the individual an employee of the organisation acting in that capacity?',
                   'Risk of the country of residence',
                   'Is the individual a politically exposed person?');
            -- KYC required from a score of 8 (I-007): the exempt line is 7; the medium line follows the tiers (16)
            update xxcmp_questionnaires
               set low_risk_max_score = 7, medium_risk_max_score = 16
             where questionnaire_code = c.questionnaire_code;
        end if;
    end loop;
    -- requests not yet submitted answer the new questions too
    insert into xxcmp_request_answers (request_id, case_id, respondent_type, question_id)
    select r.request_id, null, 'REQUESTER', q.question_id
      from xxcmp_requests r
      join xxcmp_questions q on q.questionnaire_code = r.questionnaire_code
     where r.request_status in ('DRAFT', 'INFO_NEEDED')
       and q.enabled_flag = 'Y' and q.question_text in ('Country Where Contract will be Provided',
              'Third Party Type / Geographic Origin and Ownership Structure', 'Third Party Business Relationship Type',
              'Contractual Financial Exposure (contract value in QAR or equivalent foreign currency)',
              'Has a positive related-party relationship been disclosed?')
       and not exists (select 1 from xxcmp_request_answers a
                        where a.request_id = r.request_id and a.respondent_type = 'REQUESTER' and a.question_id = q.question_id);
    -- the risk tiers: Low from 0, Medium from 9, High from 17 (only while they still hold the earlier values)
    update xxcmp_risk_tiers set min_score = 9, approved_min_score = 9
     where risk_tier = 'MEDIUM' and model_code = 'KYC' and approved_min_score = 30;
    update xxcmp_risk_tiers set min_score = 17, approved_min_score = 17
     where risk_tier = 'HIGH' and model_code = 'KYC' and approved_min_score = 60;
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
