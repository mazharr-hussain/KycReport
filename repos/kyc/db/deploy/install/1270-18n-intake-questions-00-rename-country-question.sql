--------------------------------------------------------------------------------
-- 18n KYC 123 (#433): the first screening question is "Country Where Contract will be Provided" (was "Country of Origin").
-- KYC only (XXCUS). Runs BEFORE the seed of the questions (01), which finds a question by its text: on a database that has the old
-- text, the question (and its translations) is renamed here, so the seed does not add a second one. A database that has the new text
-- (a fresh install) is not touched. Idempotent.
--------------------------------------------------------------------------------
begin
    update xxcmp_questions q
       set question_text = 'Country Where Contract will be Provided'
     where question_text = 'Country of Origin'
       and not exists (select 1 from xxcmp_questions n
                        where n.questionnaire_code = q.questionnaire_code
                          and n.question_text = 'Country Where Contract will be Provided');
    update xxcmp_questions_tl
       set question_text = 'Country Where Contract will be Provided'
     where question_text = 'Country of Origin';
    commit;
end;
/
