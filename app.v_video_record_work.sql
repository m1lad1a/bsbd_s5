CREATE OR REPLACE VIEW app.v_video_record_work
WITH (
    security_barrier = true,
    security_invoker = true
)
AS
SELECT
    "ID_видеозаписи",
    "ID_камеры",
    "Время_начала",
    "Время_окончания",
    "Размер_файла",
    "Статус_хранения",
    segment_id
FROM app."Видеозапись"
WHERE "Статус_хранения" = 'Активен'
WITH CASCADED CHECK OPTION;
