-- Tabel yang dibuat lewat migration tidak otomatis mendapat hak akses.
-- Tanpa grant ini, PostgREST menolak request walau RLS sudah benar.

grant select, insert, update, delete
  on all tables in schema public
  to authenticated;

grant all
  on all tables in schema public
  to service_role;

alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;

alter default privileges in schema public
  grant all on tables to service_role;
