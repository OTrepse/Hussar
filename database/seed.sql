-- EXPORTER: run on the EXISTING source database, not the new project.
-- Returns a single column containing a standalone vocabulary seed script.
-- Save the raw text as vocabulary_seed.sql and run it on the new project.
-- User accounts, pronunciation history, and credentials are not exported.
WITH statements AS (
    SELECT 0 AS phase, 0::bigint AS sort_id, 0::bigint AS sort_id_2,
           'BEGIN;'::text AS statement
    UNION ALL
    SELECT 1, id, 0,
           format('INSERT INTO public.courses (id, name, description) OVERRIDING SYSTEM VALUE VALUES (%L, %L, %L);',
                  id, name, description)
    FROM public.courses
    UNION ALL
    SELECT 2, id, 0,
           format('INSERT INTO public.practice_items (id, polish_text, english_text, difficulty, category, phonetic_pronunciation_text) OVERRIDING SYSTEM VALUE VALUES (%L, %L, %L, %L, %L, %L);',
                  id, polish_text, english_text, difficulty, category, phonetic_pronunciation_text)
    FROM public.practice_items
    UNION ALL
    SELECT 3, course_id, practice_item_id,
           format('INSERT INTO public.course_practice_items (course_id, practice_item_id) VALUES (%L, %L);',
                  course_id, practice_item_id)
    FROM public.course_practice_items
    UNION ALL
    SELECT 4, 1, 0,
           'SELECT setval(pg_get_serial_sequence(''public.courses'', ''id''), COALESCE(MAX(id), 1), MAX(id) IS NOT NULL) FROM public.courses;'
    UNION ALL
    SELECT 4, 2, 0,
           'SELECT setval(pg_get_serial_sequence(''public.practice_items'', ''id''), COALESCE(MAX(id), 1), MAX(id) IS NOT NULL) FROM public.practice_items;'
    UNION ALL
    SELECT 5, 0, 0, 'COMMIT;'
)
SELECT string_agg(statement, E'\n' ORDER BY phase, sort_id, sort_id_2) AS seed_sql
FROM statements;
