CREATE POLICY camera_auditor_policy
ON app."Камера"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY video_auditor_policy
ON app."Видеозапись"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY event_auditor_policy
ON app."Событие_камеры"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY access_auditor_policy
ON app."Доступ_к_камере"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY incident_auditor_policy
ON app."Инцидент"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);