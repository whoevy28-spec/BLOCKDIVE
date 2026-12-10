ALTER TABLE public.blockdive_leaderboard
  DROP CONSTRAINT IF EXISTS blockdive_leaderboard_best_score_check;
ALTER TABLE public.blockdive_leaderboard
  ADD CONSTRAINT blockdive_leaderboard_best_score_check
  CHECK (best_score >= 0 AND best_score <= 1400);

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
  IF p_score IS NULL OR p_score < 0 OR p_score > 1400 THEN
    RAISE EXCEPTION 'Invalid score';
  END IF;
  v_key := lower(regexp_replace(trim(p_nickname), '\s+', ' ', 'g'));
  PERFORM pg_advisory_xact_lock(hashtext(v_key));
  SELECT best_score INTO v_previous FROM public.blockdive_leaderboard WHERE nickname_key = v_key;
  INSERT INTO public.blockdive_leaderboard (nickname_key, nickname, best_score)
    VALUES (v_key, trim(p_nickname), p_score)
    ON CONFLICT (nickname_key) DO UPDATE SET
      nickname = CASE WHEN EXCLUDED.best_score > blockdive_leaderboard.best_score THEN EXCLUDED.nickname ELSE blockdive_leaderboard.nickname END,
      best_score = GREATEST(blockdive_leaderboard.best_score, EXCLUDED.best_score),
      updated_at = CASE WHEN EXCLUDED.best_score > blockdive_leaderboard.best_score THEN NOW() ELSE blockdive_leaderboard.updated_at END;
  RETURN QUERY SELECT (v_previous IS NULL OR p_score > v_previous);
END;
$$;
