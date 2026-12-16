CREATE OR REPLACE VIEW app.v_camera_statistics
WITH (
    security_barrier = true,
    security_invoker = true
)
AS
SELECT
    c.segment_id,
    COUNT(DISTINCT c."ID_камеры") AS camera_count,
    COUNT(DISTINCT v."ID_видеозаписи") AS video_count,
    COALESCE(SUM(v."Размер_файла"), 0) AS total_video_size
FROM app."Камера" c
LEFT JOIN app."Видеозапись" v
    ON c."ID_камеры" = v."ID_камеры"
   AND c.segment_id = v.segment_id
GROUP BY c.segment_id;
