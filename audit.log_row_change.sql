CREATE OR REPLACE FUNCTION audit.log_row_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $function$
DECLARE
    id_key text;
    safe_keys text[];
    old_row jsonb;
    new_row jsonb;
    old_snapshot jsonb;
    new_snapshot jsonb;
    changed text[] := ARRAY[]::text[];
BEGIN
    IF TG_TABLE_SCHEMA <> 'app'
       OR TG_OP NOT IN ('UPDATE', 'DELETE') THEN
        RAISE EXCEPTION 'Unexpected audit trigger context';
    END IF;

    CASE TG_TABLE_NAME
        WHEN 'Камера' THEN
            id_key := 'ID_камеры';
            safe_keys := ARRAY[
                'ID_камеры',
                'ID_типа_камеры',
                'ID_местоположения',
                'Наименование_камеры',
                'IP-адрес',
                'Статус',
                'Дата_установки',
                'segment_id'
            ];

        WHEN 'Видеозапись' THEN
            id_key := 'ID_видеозаписи';
            safe_keys := ARRAY[
                'ID_видеозаписи',
                'ID_камеры',
                'Время_начала',
                'Время_окончания',
                'Размер_файла',
                'Статус_хранения',
                'segment_id'
            ];

        WHEN 'Инцидент' THEN
            id_key := 'ID_инцидента';
            safe_keys := ARRAY[
                'ID_инцидента',
                'ID_пользователя',
                'ID_камеры',
                'Тип_инцидента',
                'Критичность',
                'Время_обнаружения',
                'Статус',
                'segment_id'
            ];

        ELSE
            RAISE EXCEPTION 'Unexpected audited table: %',
                TG_TABLE_NAME;
    END CASE;

    old_row := to_jsonb(OLD);

    SELECT COALESCE(
        jsonb_object_agg(
            e.key,
            CASE
                WHEN e.key = 'IP-адрес'
                     AND e.value <> 'null'::jsonb
                THEN to_jsonb(
                    CASE
                        WHEN (e.value #>> '{}') ~
                             '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'
                        THEN split_part(e.value #>> '{}', '.', 1)
                             || '.***.***.***'
                        ELSE '***'
                    END
                )
                ELSE e.value
            END
        ),
        '{}'::jsonb
    )
    INTO old_snapshot
    FROM jsonb_each(old_row) AS e
    WHERE e.key = ANY(safe_keys);

    IF TG_OP = 'UPDATE' THEN
        new_row := to_jsonb(NEW);

        SELECT COALESCE(
            jsonb_object_agg(
                e.key,
                CASE
                    WHEN e.key = 'IP-адрес'
                         AND e.value <> 'null'::jsonb
                    THEN to_jsonb(
                        CASE
                            WHEN (e.value #>> '{}') ~
                                 '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'
                            THEN split_part(e.value #>> '{}', '.', 1)
                                 || '.***.***.***'
                            ELSE '***'
                        END
                    )
                    ELSE e.value
                END
            ),
            '{}'::jsonb
        )
        INTO new_snapshot
        FROM jsonb_each(new_row) AS e
        WHERE e.key = ANY(safe_keys);

        SELECT COALESCE(
            array_agg(k.key ORDER BY k.key),
            ARRAY[]::text[]
        )
        INTO changed
        FROM unnest(safe_keys) AS k(key)
        WHERE old_row -> k.key IS DISTINCT FROM
              new_row -> k.key;
    END IF;

    INSERT INTO audit.row_change_log (
        login_role,
        session_role,
        schema_name,
        table_name,
        operation,
        row_id,
        segment_id,
        old_data,
        new_data,
        changed_fields
    )
    VALUES (
        session_user,
        COALESCE(
            NULLIF(current_setting('role', true), 'none'),
            session_user::text
        )::name,
        TG_TABLE_SCHEMA,
        TG_TABLE_NAME,
        TG_OP,
        (old_row ->> id_key)::bigint,
        (old_row ->> 'segment_id')::integer,
        old_snapshot,
        new_snapshot,
        changed
    );

    RETURN NULL;
END;
$function$;

ALTER FUNCTION audit.log_row_change()
OWNER TO lab4_audit_writer;

REVOKE ALL ON FUNCTION audit.log_row_change()
FROM PUBLIC;
