-- Run this once in the Supabase SQL Editor.
CREATE TABLE IF NOT EXISTS public.blockdive_leaderboard (
  nickname_key TEXT PRIMARY KEY,
  nickname TEXT NOT NULL,
  best_score INTEGER NOT NULL CHECK (best_score >= 0 AND best_score <= 700),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS blockdive_leaderboard_best_score_idx
  ON public.blockdive_leaderboard (best_score DESC, updated_at ASC);

ALTER TABLE public.blockdive_leaderboard ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.submit_blockdive_score(p_nickname TEXT, p_score INTEGER)
RETURNS TABLE (improved BOOLEAN)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_key TEXT;
  v_previous INTEGER;
BEGIN
  IF p_nickname IS NULL OR p_nickname !~ '^[A-Za-z0-9 _.-]{2,20}$' THEN
    RAISE EXCEPTION 'Invalid nickname';
  END IF;
  IF p_score IS NULL OR p_score < 0 OR p_score > 700 THEN
    RAISE EXCEPTION 'Invalid score';
  END IF;

  v_key := lower(regexp_replace(trim(p_nickname), '\s+', ' ', 'g'));
  -- Serialize submissions per nickname so a lower concurrent score cannot replace a higher one.
  PERFORM pg_advisory_xact_lock(hashtext(v_key));
  SELECT best_score INTO v_previous
    FROM public.blockdive_leaderboard
    WHERE nickname_key = v_key;

  INSERT INTO public.blockdive_leaderboard (nickname_key, nickname, best_score)
    VALUES (v_key, trim(p_nickname), p_score)
    ON CONFLICT (nickname_key) DO UPDATE SET
      nickname = CASE
        WHEN EXCLUDED.best_score > blockdive_leaderboard.best_score THEN EXCLUDED.nickname
        ELSE blockdive_leaderboard.nickname
      END,
      best_score = GREATEST(blockdive_leaderboard.best_score, EXCLUDED.best_score),
      updated_at = CASE
        WHEN EXCLUDED.best_score > blockdive_leaderboard.best_score THEN NOW()
        ELSE blockdive_leaderboard.updated_at
      END;

  RETURN QUERY SELECT (v_previous IS NULL OR p_score > v_previous);
END;
$$;

REVOKE ALL ON FUNCTION public.submit_blockdive_score(TEXT, INTEGER) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.submit_blockdive_score(TEXT, INTEGER) TO service_role;
