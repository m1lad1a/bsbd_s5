------------------------------- SELECT
CREATE POLICY camera_select_policy
ON app."Камера"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1
            FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND EXISTS (
            SELECT 1
            FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Камера".segment_id
        )
    )
);

CREATE POLICY video_select_policy
ON app."Видеозапись"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Видеозапись".segment_id
        )
    )
);

CREATE POLICY event_select_policy
ON app."Событие_камеры"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Событие_камеры".segment_id
        )
    )
);

CREATE POLICY access_select_policy
ON app."Доступ_к_камере"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Доступ_к_камере".segment_id
        )
    )
);

CREATE POLICY incident_select_policy
ON app."Инцидент"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Инцидент".segment_id
        )
    )
);


---------------------- INSERT
CREATE POLICY camera_insert_policy
ON app."Камера"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Камера".segment_id
        )
    )
);

CREATE POLICY video_insert_policy
ON app."Видеозапись"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Видеозапись".segment_id
        )
    )
);

CREATE POLICY event_insert_policy
ON app."Событие_камеры"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Событие_камеры".segment_id
        )
    )
);

CREATE POLICY access_insert_policy
ON app."Доступ_к_камере"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Доступ_к_камере".segment_id
        )
    )
);

CREATE POLICY incident_insert_policy
ON app."Инцидент"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Инцидент".segment_id
        )
    )
);



---------------------------- UPDATE
CREATE POLICY camera_update_policy
ON app."Камера"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Камера".segment_id
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Камера".segment_id
        )
    )
);

CREATE POLICY video_update_policy
ON app."Видеозапись"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Видеозапись".segment_id
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Видеозапись".segment_id
        )
    )
);

CREATE POLICY event_update_policy
ON app."Событие_камеры"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Событие_камеры".segment_id
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Событие_камеры".segment_id
        )
    )
);

CREATE POLICY access_update_policy
ON app."Доступ_к_камере"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Доступ_к_камере".segment_id
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Доступ_к_камере".segment_id
        )
    )
);

CREATE POLICY incident_update_policy
ON app."Инцидент"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Инцидент".segment_id
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Инцидент".segment_id
        )
    )
);



----------------------------- DELETE
CREATE POLICY camera_delete_policy
ON app."Камера"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Камера".segment_id
        )
    )
);

CREATE POLICY video_delete_policy
ON app."Видеозапись"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Видеозапись".segment_id
        )
    )
);

CREATE POLICY event_delete_policy
ON app."Событие_камеры"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Событие_камеры".segment_id
        )
    )
);

CREATE POLICY access_delete_policy
ON app."Доступ_к_камере"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Доступ_к_камере".segment_id
        )
    )
);

CREATE POLICY incident_delete_policy
ON app."Инцидент"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" =
                NULLIF(current_setting('app.actor_id', true), '')::integer
              AND us.segment_id = app."Инцидент".segment_id
        )
    )
);
