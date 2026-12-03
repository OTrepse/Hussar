ALTER TABLE public.pronunciation_history
    ENABLE ROW LEVEL SECURITY;

CREATE POLICY pronunciation_history_select_own
    ON public.pronunciation_history
    AS PERMISSIVE
    FOR SELECT
                   TO authenticated
                   USING ((SELECT auth.uid()) = user_id);

CREATE POLICY pronunciation_history_insert_own
    ON public.pronunciation_history
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY pronunciation_history_update_own
    ON public.pronunciation_history
    AS PERMISSIVE
    FOR UPDATE
                          TO authenticated
                          USING ((SELECT auth.uid()) = user_id)
        WITH CHECK ((SELECT auth.uid()) = user_id);