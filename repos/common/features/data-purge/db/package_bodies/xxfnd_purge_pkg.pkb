--------------------------------------------------------------------------------
-- XXFND_PURGE_PKG (COMMON, schema XXFUSION): removes one application's transaction data held by COMMON.
--
create or replace package body xxfnd_purge_pkg as

    g_total pls_integer := 0;

    procedure say(p_label in varchar2, p_rows in number) is
    begin
        dbms_output.put_line(rpad(p_label, 46) || p_rows);
        g_total := g_total + p_rows;
    end say;

    procedure check_allowed(p_application_code in varchar2, p_confirm in varchar2) is
    begin
        if sys_context('USERENV', 'SESSION_USER') <> 'ADMIN' then
            raise_application_error(-20900, 'Only the database user ADMIN may purge application data.');
        end if;
        if p_confirm is null or p_confirm <> 'DELETE ALL ' || upper(p_application_code) || ' DATA' then
            raise_application_error(-20901, 'Confirmation text wrong: pass exactly ''DELETE ALL ' || upper(p_application_code) || ' DATA''.');
        end if;
    end check_allowed;

    procedure purge_application(p_application_code    in varchar2,
                                p_confirm              in varchar2,
                                p_dry_run              in varchar2 default 'Y',
                                p_document_entities    in apex_t_varchar2 default apex_t_varchar2(),
                                p_audit_tables         in apex_t_varchar2 default apex_t_varchar2(),
                                p_apex_application_id  in number default null,
                                p_workspace            in varchar2 default null) is
        l_app  varchar2(30) := upper(p_application_code);
        l_real boolean := nvl(upper(p_dry_run), 'Y') = 'N';
        l_rfis apex_t_varchar2;
    begin
        check_allowed(l_app, p_confirm);
        g_total := 0;
        dbms_output.put_line('Application ' || l_app || ' - ' || case when l_real then 'DELETE FOR REAL' else 'DRY RUN (rolled back)' end);
        select to_char(rfi_id) bulk collect into l_rfis from xxfnd_rfis where application_code = l_app;

        -- 1. documents: the links of the application's records, of its RFIs and of its communications; then the stored
        --    files and the documents (with their versions) that nothing refers to any more
        for i in 1 .. p_document_entities.count loop
            delete from xxfnd_attached_documents where entity_name = upper(p_document_entities(i));
            say('document links of ' || upper(p_document_entities(i)), sql%rowcount);
        end loop;
        delete from xxfnd_attached_documents
         where entity_name = 'XXFND_RFIS'
           and pk1_value in (select to_char(rfi_id) from xxfnd_rfis where application_code = l_app);
        say('document links of its information requests', sql%rowcount);
        delete from xxfnd_attached_documents
         where entity_name = 'XXFND_COMMUNICATIONS'
           and pk1_value in (select to_char(communication_id) from xxfnd_communications where application_code = l_app);
        say('document links of its communications', sql%rowcount);
        delete from xxfnd_document_files f
         where to_char(f.file_id) in (
               select d.external_document_id from xxfnd_documents d
                where d.storage_type = 'DATABASE'
                  and d.category_code in (select category_code from xxfnd_document_categories where application_code = l_app)
                  and not exists (select 1 from xxfnd_attached_documents a where a.document_id = d.document_id));
        say('stored files (database storage)', sql%rowcount);
        delete from xxfnd_documents d
         where d.category_code in (select category_code from xxfnd_document_categories where application_code = l_app)
           and not exists (select 1 from xxfnd_attached_documents a where a.document_id = d.document_id);
        say('documents (and versions)', sql%rowcount);

        -- 2. communications, notifications, RFIs (rounds go with them), approval transactions (steps go with them)
        delete from xxfnd_communications where application_code = l_app;
        say('communications', sql%rowcount);
        delete from xxfnd_notifications where application_code = l_app;
        say('notifications', sql%rowcount);
        delete from xxfnd_rfis where application_code = l_app;
        say('information requests (RFIs)', sql%rowcount);
        delete from xxfnd_approval_txns
         where approval_type_code in (select approval_type_code from xxfnd_approval_types where application_code = l_app);
        say('approval transactions', sql%rowcount);

        -- 3. the audit rows of the application's tables (the caller runs this last: its own deletes wrote audit rows)
        for i in 1 .. p_audit_tables.count loop
            delete from xxfnd_audit_log where table_name = upper(p_audit_tables(i));
            say('audit rows of ' || upper(p_audit_tables(i)), sql%rowcount);
        end loop;
        dbms_output.put_line(rpad('TOTAL rows', 46) || g_total);

        if not l_real then
            rollback;
            dbms_output.put_line('Rolled back - nothing was deleted. Call again with P_DRY_RUN => ''N'' to delete.');
            return;
        end if;
        commit;
        dbms_output.put_line('Committed.');

        -- 4. end the application's open workflows and tasks (APEX engine). APEX finds an instance only from a session of the
        --    application that owns it, and only its initiator (or an administrator) may end it: so each one is ended in a
        --    session of its application as its own initiator, like the application itself does. One that cannot be ended is reported.
        if p_workspace is not null then
            apex_util.set_workspace(p_workspace);
            for w in (select workflow_id, application_id, nvl(initiator, 'ADMIN') initiator
                        from apex_workflows
                       where state_code in ('ACTIVE', 'SUSPENDED', 'FAULTED')
                         and ((p_apex_application_id is not null and application_id = p_apex_application_id)
                              or detail_pk in (select column_value from table(l_rfis)))) loop
                begin
                    apex_session.create_session(p_app_id => w.application_id, p_page_id => 1, p_username => w.initiator);
                    apex_workflow.terminate(p_instance_id => w.workflow_id);
                    apex_session.delete_session;
                exception when others then
                    begin apex_session.delete_session; exception when others then null; end;
                    dbms_output.put_line('workflow ' || w.workflow_id || ': ' || sqlerrm);
                end;
            end loop;
            for t in (select task_id, application_id, nvl(initiator, 'ADMIN') initiator
                        from apex_tasks
                       where state_code in ('UNASSIGNED', 'ASSIGNED', 'INFO_REQUESTED')
                         and ((p_apex_application_id is not null and application_id = p_apex_application_id)
                              or detail_pk in (select column_value from table(l_rfis)))) loop
                begin
                    apex_session.create_session(p_app_id => t.application_id, p_page_id => 1, p_username => t.initiator);
                    apex_human_task.cancel_task(p_task_id => t.task_id);
                    apex_session.delete_session;
                exception when others then
                    begin apex_session.delete_session; exception when others then null; end;
                    dbms_output.put_line('task ' || t.task_id || ': ' || sqlerrm);
                end;
            end loop;
            commit;
            dbms_output.put_line('Open workflows and tasks of the application ended.');
        end if;
    exception
        when others then
            rollback;
            raise;
    end purge_application;

end xxfnd_purge_pkg;
/
