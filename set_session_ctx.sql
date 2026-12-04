CREATE OR REPLACE FUNCTION app.set_session_ctx(
    p_segment_id integer,
    p_actor_id integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_role name;
    v_is_auditor boolean;
BEGIN
    v_role := COALESCE(
        NULLIF(current_setting('role', true), 'none'),
        session_user::text
    )::name;

    IF NOT EXISTS (
        SELECT 1
        FROM app."Пользователь_системы"
        WHERE "ID_пользователя" = p_actor_id
          AND "Активен" = true
    ) THEN
        RAISE EXCEPTION 'Пользователь не найден или заблокирован';
    END IF;

    v_is_auditor := pg_has_role(v_role, 'auditor', 'member');

    IF NOT v_is_auditor THEN

        IF NOT EXISTS (
            SELECT 1
            FROM app."Роль_сегмент"
            WHERE role_name = v_role
              AND segment_id = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Роли % запрещён доступ к сегменту %',
                v_role, p_segment_id;
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM app."Пользователь_сегмент"
            WHERE "ID_пользователя" = p_actor_id
              AND segment_id = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Пользователь не имеет доступа к указанному сегменту';
        END IF;

    ELSE

        IF NOT EXISTS (
            SELECT 1
            FROM ref."Сегмент"
            WHERE "ID_сегмента" = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Указанный сегмент не существует';
        END IF;

    END IF;

    PERFORM set_config(
        'app.segment_id',
        p_segment_id::text,
        true
    );

    PERFORM set_config(
        'app.actor_id',
        p_actor_id::text,
        true
    );
END;
$$;