CREATE ROLE lab4_audit_writer NOLOGIN;

CREATE TABLE audit.row_change_log (
    log_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    login_role name NOT NULL,
    session_role name NOT NULL,
    schema_name name NOT NULL,
    table_name name NOT NULL,
    operation text NOT NULL
        CHECK (operation IN ('UPDATE', 'DELETE')),
    row_id bigint NOT NULL,
    segment_id integer NOT NULL,
    old_data jsonb NOT NULL,
    new_data jsonb,
    changed_fields text[] NOT NULL,
    CHECK (
        (operation = 'DELETE' AND new_data IS NULL)
        OR
        (operation = 'UPDATE' AND new_data IS NOT NULL)
    )
);

ALTER TABLE audit.row_change_log
OWNER TO lab4_audit_writer;

GRANT USAGE ON SCHEMA audit
TO lab4_audit_writer;

GRANT INSERT ON audit.row_change_log
TO lab4_audit_writer;

GRANT USAGE ON SEQUENCE audit.row_change_log_log_id_seq
TO lab4_audit_writer;

REVOKE ALL ON audit.row_change_log
FROM PUBLIC;
