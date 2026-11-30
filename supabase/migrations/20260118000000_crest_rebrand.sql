-- Migration: 20260118000000_crest_rebrand.sql
-- Crest Rebrand (CP currency & reserved brand usernames)
-- 1. Reserve 'crest', 'crest_official', 'crest_admin' in public.reserved_usernames
-- 2. Update evaluate_achievements() notification text from KP -> CP while preserving
--    existing internal ledger schema and security posture (AGENTS.md Rules 6, 7, 9).

-- ============================================================
-- 1. RESERVE CREST BRAND USERNAMES
-- ============================================================
INSERT INTO public.reserved_usernames (username, reason)
VALUES
    ('crest', 'brand reserved'),
    ('crest_official', 'brand reserved'),
    ('crest_admin', 'brand reserved')
ON CONFLICT (username) DO NOTHING;

-- ============================================================
-- 2. UPDATE ACHIEVEMENT PUSH NOTIFICATION COPY (KP -> CP)
-- ============================================================
-- Why SECURITY DEFINER is needed (AGENTS.md Rule 9):
-- Evaluates unlock criteria, inserts into user_achievements, awards idempotent
-- achievement_reward rows in kp_ledger, and enqueues notifications into
-- notification_outbox without exposing write privileges to authenticated clients.
CREATE OR REPLACE FUNCTION public.evaluate_achievements(
    p_user_id uuid,
    p_trigger_event text,
    p_event_data jsonb DEFAULT '{}'::jsonb
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_ach           record;
    v_unlocked      boolean;
    v_count         bigint;
    v_quantity      double precision;
    v_rank          bigint;
    v_streak        integer;
    v_day_local     date := CURRENT_DATE;
    v_idem_key      text;
BEGIN
    IF p_user_id IS NULL THEN
        RETURN;
    END IF;

    FOR v_ach IN
        SELECT a.id, a.key, a.display_name, a.condition_type, a.condition_value, a.reward_kp
        FROM public.achievements a
        WHERE NOT EXISTS (
            SELECT 1 FROM public.user_achievements ua
            WHERE ua.user_id = p_user_id AND ua.achievement_id = a.id
        )
    LOOP
        v_unlocked := false;

        CASE v_ach.condition_type
            WHEN 'activity_count' THEN
                IF p_trigger_event = 'activity_submitted' THEN
                    SELECT COUNT(*) INTO v_count FROM public.activities WHERE user_id = p_user_id;
                    IF v_count >= (v_ach.condition_value->>'min_count')::bigint THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            WHEN 'streak_days' THEN
                IF p_trigger_event IN ('streak_updated', 'activity_submitted') THEN
                    SELECT current_streak INTO v_streak FROM public.user_streaks WHERE user_id = p_user_id;
                    IF v_streak IS NOT NULL AND v_streak >= (v_ach.condition_value->>'min_days')::integer THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            WHEN 'cumulative_quantity' THEN
                IF p_trigger_event = 'activity_submitted' THEN
                    SELECT COALESCE(SUM(a.quantity), 0) INTO v_quantity
                    FROM public.activities a
                    JOIN public.habits h ON h.id = a.habit_id
                    WHERE a.user_id = p_user_id AND h.key = (v_ach.condition_value->>'habit_key');

                    IF v_quantity >= (v_ach.condition_value->>'min_quantity')::double precision THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            WHEN 'city_rank' THEN
                IF p_trigger_event IN ('leaderboard_refreshed', 'activity_submitted') THEN
                    SELECT city_rank INTO v_rank FROM public.leaderboard_daily WHERE user_id = p_user_id;
                    IF v_rank IS NOT NULL AND v_rank <= (v_ach.condition_value->>'max_rank')::bigint THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            WHEN 'challenge_win' THEN
                IF p_trigger_event = 'challenge_finalized' THEN
                    IF (p_event_data->>'finish_rank')::integer = 1 THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            WHEN 'friend_count' THEN
                IF p_trigger_event = 'friend_added' THEN
                    SELECT COUNT(*) INTO v_count
                    FROM public.friendships
                    WHERE status = 'accepted' AND (requester_id = p_user_id OR addressee_id = p_user_id);

                    IF v_count >= (v_ach.condition_value->>'min_friends')::bigint THEN
                        v_unlocked := true;
                    END IF;
                END IF;

            ELSE
                v_unlocked := false;
        END CASE;

        IF v_unlocked THEN
            INSERT INTO public.user_achievements (user_id, achievement_id, unlocked_at)
            VALUES (p_user_id, v_ach.id, now())
            ON CONFLICT (user_id, achievement_id) DO NOTHING;

            v_idem_key := 'achievement:' || v_ach.id || ':' || p_user_id;

            INSERT INTO public.kp_ledger (
                user_id, amount, type, source_type, source_id,
                idempotency_key, day_local, metadata, created_at
            ) VALUES (
                p_user_id,
                v_ach.reward_kp,
                'achievement_reward',
                'achievement',
                v_ach.id::text,
                v_idem_key,
                v_day_local,
                jsonb_build_object(
                    'achievement_id', v_ach.id,
                    'achievement_key', v_ach.key,
                    'reward_kp', v_ach.reward_kp
                ),
                now()
            )
            ON CONFLICT (idempotency_key) DO NOTHING;

            -- Enqueue achievement notification with Crest Points (CP) label
            PERFORM public.enqueue_notification(
                p_user_id,
                'achievement',
                'Achievement Unlocked!',
                'You earned ' || v_ach.display_name || '! ' || v_ach.reward_kp::text || ' CP added.',
                jsonb_build_object('achievement_id', v_ach.id, 'key', v_ach.key, 'reward_kp', v_ach.reward_kp)
            );
        END IF;

    END LOOP;
END;
$$;

REVOKE ALL ON FUNCTION public.evaluate_achievements(uuid, text, jsonb) FROM PUBLIC, anon, authenticated;
