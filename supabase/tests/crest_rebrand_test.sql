-- Test: crest_rebrand_test.sql
-- Verifies Crest rebrand migration:
-- 1. 'crest', 'crest_official', 'crest_admin' reserved via reserved_usernames & rejected by set_username()
-- 2. RLS on reserved_usernames allows authenticated SELECT and blocks authenticated INSERT
-- 3. evaluate_achievements() enqueues notification copy with 'CP added.' (never 'KP added.')

BEGIN;

SELECT plan(5);

-- ============================================================
-- SETUP TEST USER
-- ============================================================
INSERT INTO auth.users (id, email, role, aud, instance_id)
VALUES (
    'e1000001-0000-0000-0000-000000000001'::uuid,
    'crest_rebrand_test@crest.app',
    'authenticated',
    'authenticated',
    '00000000-0000-0000-0000-000000000000'::uuid
);

-- ============================================================
-- TEST 1: Reserved brand usernames rejected by set_username()
-- ============================================================
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"e1000001-0000-0000-0000-000000000001","role":"authenticated"}', true);

SELECT throws_ok(
    $$SELECT public.set_username('crest')$$,
    '23514',
    NULL,
    'set_username rejects reserved username: crest'
);

SELECT throws_ok(
    $$SELECT public.set_username('crest_official')$$,
    '23514',
    NULL,
    'set_username rejects reserved username: crest_official'
);

-- ============================================================
-- TEST 2: RLS on reserved_usernames (positive read / negative write)
-- ============================================================
SELECT is(
    (SELECT COUNT(*)::integer FROM public.reserved_usernames WHERE username IN ('crest', 'crest_official', 'crest_admin')),
    3,
    'RLS: authenticated users can read reserved Crest usernames'
);

SELECT throws_ok(
    $$INSERT INTO public.reserved_usernames (username, reason) VALUES ('crest_fake', 'test')$$,
    '42501',
    NULL,
    'RLS: authenticated users cannot insert into reserved_usernames'
);

-- ============================================================
-- TEST 3: evaluate_achievements notification text uses CP instead of KP
-- ============================================================
SET LOCAL ROLE postgres;
INSERT INTO public.activities (user_id, habit_id, quantity, unit, started_at, ended_at, day_local, source)
VALUES (
    'e1000001-0000-0000-0000-000000000001'::uuid,
    (SELECT id FROM public.habits WHERE key = 'steps' LIMIT 1),
    5000,
    'steps',
    now() - interval '1 hour',
    now(),
    CURRENT_DATE,
    'healthkit'
);

SELECT public.evaluate_achievements(
    'e1000001-0000-0000-0000-000000000001'::uuid,
    'activity_submitted',
    '{}'::jsonb
);

SELECT is(
    (SELECT body FROM public.notification_outbox
     WHERE user_id = 'e1000001-0000-0000-0000-000000000001'::uuid
       AND type = 'achievement'
     ORDER BY id DESC LIMIT 1),
    'You earned First Steps! 50 CP added.',
    'Achievement unlock notification credits 50 CP added.'
);

SELECT * FROM finish();
ROLLBACK;
