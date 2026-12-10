
-- release 149 (#423): one document category offered by the Add Documents dialog (XXFND_ATTACH_PKG.CATEGORIES_FOR)
create or replace type xxfnd_category_row force as object (
    category_code varchar2(30),
    category_name varchar2(240)
);
/
