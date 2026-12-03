CREATE TABLE public.courses (
                                id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                name text NOT NULL UNIQUE,
                                description text
);

CREATE TABLE public.practice_items (
                                       id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                       polish_text text NOT NULL,
                                       english_text text NOT NULL,
                                       difficulty text NOT NULL,
                                       category text NOT NULL,
                                       phonetic_pronunciation_text text
);

CREATE TABLE public.course_practice_items (
                                              course_id bigint NOT NULL
                                                  REFERENCES public.courses(id) ON DELETE CASCADE,
                                              practice_item_id bigint NOT NULL
                                                  REFERENCES public.practice_items(id) ON DELETE CASCADE,
                                              PRIMARY KEY (course_id, practice_item_id)
);

CREATE TABLE public.pronunciation_history (
                                              id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
                                              user_id uuid NOT NULL
                                                  REFERENCES auth.users(id) ON DELETE CASCADE,
                                              word_id bigint NOT NULL
                                                  REFERENCES public.practice_items(id),
                                              word_text text NOT NULL,
                                              score double precision NOT NULL,
                                              feedback text,
                                              standard_score double precision,
                                              contextual_score double precision,
                                              attempted_at timestamptz NOT NULL DEFAULT now(),
                                              CONSTRAINT pronunciation_history_user_word_key
                                                  UNIQUE (user_id, word_id),
                                              CONSTRAINT pronunciation_history_word_text_check
                                                  CHECK (length(btrim(word_text)) > 0),
                                              CONSTRAINT pronunciation_history_score_check
                                                  CHECK (score BETWEEN 0 AND 100),
                                              CONSTRAINT pronunciation_history_standard_score_check
                                                  CHECK (standard_score BETWEEN 0 AND 100),
                                              CONSTRAINT pronunciation_history_contextual_score_check
                                                  CHECK (contextual_score BETWEEN 0 AND 100),
                                              CONSTRAINT pronunciation_history_attempted_at_check
                                                  CHECK (isfinite(attempted_at))
);