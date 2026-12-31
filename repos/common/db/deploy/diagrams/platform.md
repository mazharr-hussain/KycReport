# platform

```mermaid
graph LR
    xxfnd_audit_log --> xxfnd_audit_pkg
    xxfnd_audit_log --> xxfnd_ddl_pkg
    xxfnd_audit_pkg --> xxfnd_audit_log
    xxfnd_audit_pkg --> xxfnd_util_pkg
    xxfnd_data_model_pkg --> xxfnd_application_pkg
    xxfnd_data_model_pkg --> xxfnd_applications
    xxfnd_data_model_pkg --> xxfnd_dm_app_scopes
    xxfnd_data_model_pkg --> xxfnd_dm_table_groups
    xxfnd_data_model_pkg --> xxfnd_error_pkg
    xxfnd_data_model_pkg --> xxfnd_privilege_pkg
    xxfnd_data_model_pkg --> xxfnd_util_pkg
    xxfnd_data_model_pkg --> xxfnd_vpd_pkg
    xxfnd_data_tool_pkg --> xxfnd_application_pkg
    xxfnd_data_tool_pkg --> xxfnd_data_tool_runs
    xxfnd_data_tool_pkg --> xxfnd_data_tools
    xxfnd_data_tool_pkg --> xxfnd_error_pkg
    xxfnd_data_tool_pkg --> xxfnd_lookup_values
    xxfnd_data_tool_pkg --> xxfnd_privilege_pkg
    xxfnd_data_tool_pkg --> xxfnd_util_pkg
    xxfnd_data_tool_runs --> xxfnd_data_tools
    xxfnd_data_tool_runs --> xxfnd_ddl_pkg
    xxfnd_data_tool_runs --> xxfnd_schema_pkg
    xxfnd_data_tools --> xxfnd_ddl_pkg
    xxfnd_data_tools --> xxfnd_schema_pkg
    xxfnd_dm_app_scopes --> xxfnd_applications
    xxfnd_dm_app_scopes --> xxfnd_ddl_pkg
    xxfnd_dm_table_groups --> xxfnd_applications
    xxfnd_dm_table_groups --> xxfnd_data_model_pkg
    xxfnd_dm_table_groups --> xxfnd_ddl_pkg
    xxfnd_help_material --> xxfnd_ddl_pkg
    xxfnd_help_material --> xxfnd_schema_pkg
    xxfnd_help_pkg --> xxfnd_application_pkg
    xxfnd_help_pkg --> xxfnd_applications
    xxfnd_help_pkg --> xxfnd_help_material
    xxfnd_help_pkg --> xxfnd_privilege_pkg
    xxfnd_purge_pkg --> xxfnd_approval_txns
    xxfnd_purge_pkg --> xxfnd_approval_types
    xxfnd_purge_pkg --> xxfnd_attached_documents
    xxfnd_purge_pkg --> xxfnd_audit_log
    xxfnd_purge_pkg --> xxfnd_communications
    xxfnd_purge_pkg --> xxfnd_data_tool_pkg
    xxfnd_purge_pkg --> xxfnd_data_tools
    xxfnd_purge_pkg --> xxfnd_document_categories
    xxfnd_purge_pkg --> xxfnd_document_files
    xxfnd_purge_pkg --> xxfnd_documents
    xxfnd_purge_pkg --> xxfnd_error_pkg
    xxfnd_purge_pkg --> xxfnd_lookup_values
    xxfnd_purge_pkg --> xxfnd_notifications
    xxfnd_purge_pkg --> xxfnd_rfis
    xxfnd_purge_pkg --> xxfnd_util_pkg
    xxfnd_retention_policies --> xxfnd_ddl_pkg
```
