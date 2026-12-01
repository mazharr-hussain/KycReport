# data-tools

```mermaid
graph LR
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
```
