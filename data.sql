-- Sample data generator for the game localization LSP database (PostgreSQL)

TRUNCATE expressed_in, assigned_to, speaks, LocalizationTask, GlossaryTerm,
         GameSection, game, translator, language, client
         RESTART IDENTITY CASCADE;

SELECT setseed(0.343);  -- same "random" data every run

-- ---------------------------------------------------------------- language (real)
INSERT INTO language (language_code, name, script) VALUES
    ('en',    'English',                 'Latin'),
    ('ja',    'Japanese',                'Japanese'),
    ('ko',    'Korean',                  'Hangul'),
    ('zh-CN', 'Chinese (Simplified)',    'Han'),
    ('zh-TW', 'Chinese (Traditional)',   'Han'),
    ('es-ES', 'Spanish (Spain)',         'Latin'),
    ('es-MX', 'Spanish (Mexico)',        'Latin'),
    ('fr',    'French',                  'Latin'),
    ('de',    'German',                  'Latin'),
    ('it',    'Italian',                 'Latin'),
    ('pt-BR', 'Portuguese (Brazil)',     'Latin'),
    ('ru',    'Russian',                 'Cyrillic'),
    ('pl',    'Polish',                  'Latin'),
    ('tr',    'Turkish',                 'Latin'),
    ('ar',    'Arabic',                  'Arabic'),
    ('th',    'Thai',                    'Thai'),
    ('vi',    'Vietnamese',              'Latin'),
    ('id',    'Indonesian',              'Latin'),
    ('uk',    'Ukrainian',               'Cyrillic'),
    ('nl',    'Dutch',                   'Latin');

-- ---------------------------------------------------------------- client (fictional)
INSERT INTO client (name, email) VALUES
    ('Lantern Peak Games',      'contact@lanternpeak.example'),
    ('Northwind Interactive',   'contact@northwind.example'),
    ('Pixel Harbor Studios',    'contact@pixelharbor.example'),
    ('Ember Gate Publishing',   'contact@embergate.example'),
    ('Cobalt Fox Entertainment','contact@cobaltfox.example'),
    ('Moss and Moth Games',     'contact@mossmoth.example'),
    ('Starling Works',          'contact@starlingworks.example'),
    ('Ironleaf Digital',        'contact@ironleaf.example');

-- ---------------------------------------------------------------- translator (fake people)
INSERT INTO translator (name, email, salary)
SELECT f[(i - 1) % 20 + 1] || ' ' || l[((i - 1) * 7) % 20 + 1],
       lower(f[(i - 1) % 20 + 1] || '.' || l[((i - 1) * 7) % 20 + 1]) || '.' || i || '@gamelsp.example',
       round((45000 + random() * 50000)::numeric, 2)
FROM generate_series(1, 40) AS i,
     (SELECT ARRAY['Aiko','Marco','Priya','Lucas','Sofia','Daniel','Mei','Omar','Hannah','Yuki',
                   'Carlos','Elena','Noah','Fatima','Jin','Isabella','Arjun','Chloe','Mateo','Zara'] AS f,
             ARRAY['Tanaka','Rossi','Patel','Silva','Novak','Kim','Chen','Haddad','Mueller','Sato',
                   'Garcia','Petrova','Okafor','Nguyen','Dubois','Kowalski','Singh','Andersson','Lopez','Yilmaz'] AS l) AS names;

-- ---------------------------------------------------------------- speaks
-- Everyone has a native language; every language ends up with 2 native speakers.
INSERT INTO speaks (translator_id, language_id, proficiency_level)
SELECT translator_id, translator_id % 20 + 1, 'native'::proficiency
FROM translator;

INSERT INTO speaks (translator_id, language_id, proficiency_level)
SELECT translator_id, (translator_id * 7 + 3) % 20 + 1, 'advanced'::proficiency
FROM translator
ON CONFLICT DO NOTHING;

INSERT INTO speaks (translator_id, language_id, proficiency_level)
SELECT translator_id, (translator_id * 11 + 5) % 20 + 1, 'intermediate'::proficiency
FROM translator
WHERE translator_id % 2 = 0
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------- game (real titles, fictional clients)
-- Titles and release dates are public facts; double-check any date you plan to rely on.
INSERT INTO game (title, release_date, client_id)
SELECT title, release_date, (row_number() OVER () - 1) % 8 + 1
FROM (VALUES
    ('Hades',                   DATE '2020-09-17'),
    ('Celeste',                 DATE '2018-01-25'),
    ('Stardew Valley',          DATE '2016-02-26'),
    ('Hollow Knight',           DATE '2017-02-24'),
    ('Undertale',               DATE '2015-09-15'),
    ('The Witcher 3',           DATE '2015-05-19'),
    ('Portal 2',                DATE '2011-04-19'),
    ('Minecraft',               DATE '2011-11-18'),
    ('Disco Elysium',           DATE '2019-10-15'),
    ('Cyberpunk 2077',          DATE '2020-12-10'),
    ('Elden Ring',              DATE '2022-02-25'),
    ('Return of the Obra Dinn', DATE '2018-10-18'),
    ('Outer Wilds',             DATE '2019-05-28'),
    ('Among Us',                DATE '2018-06-15'),
    ('Terraria',                DATE '2011-05-16'),
    ('Slay the Spire',          DATE '2019-01-23'),
    ('Baldur''s Gate 3',        DATE '2023-08-03'),
    ('Hi-Fi Rush',              DATE '2023-01-25'),
    ('Dave the Diver',          DATE '2023-06-28'),
    ('Cuphead',                 DATE '2017-09-29'),
    ('Subnautica',              DATE '2018-01-23'),
    ('Factorio',                DATE '2020-08-14'),
    ('Dead Cells',              DATE '2018-08-07'),
    ('Persona 5',               DATE '2016-09-15'),
    ('Fez',                     DATE '2012-04-13')
) AS v(title, release_date);

-- ---------------------------------------------------------------- GameSection
-- 4 to 16 sections per game, so total word counts vary widely between games.
INSERT INTO GameSection (name, section_type, word_count, game_id)
SELECT initcap(replace(st.kind, '_', ' ')) || ' ' || s.n,
       st.kind::sectiontype,
       (CASE st.kind
            WHEN 'quest'    THEN 800 + floor(random() * 5200)
            WHEN 'dialogue' THEN 500 + floor(random() * 3500)
            WHEN 'ui'       THEN 200 + floor(random() * 1300)
            ELSE                 100 + floor(random() * 500)
        END)::int,
       g.game_id
FROM game g
CROSS JOIN LATERAL generate_series(1, 4 + (g.game_id * 7) % 13) AS s(n)
CROSS JOIN LATERAL (
    SELECT (ARRAY['quest','quest','dialogue','dialogue','ui','store_page'])[(s.n + g.game_id) % 6 + 1] AS kind
) AS st;

-- ---------------------------------------------------------------- GlossaryTerm
-- 10 distinct generic terms per game.
INSERT INTO GlossaryTerm (original_term, game_id)
SELECT (ARRAY['Mana','Health Potion','Guild','Quest Log','Level Up','Boss Fight','Inventory',
              'Save Point','Skill Tree','Respawn','Critical Hit','Fast Travel','Crafting',
              'Checkpoint','Companion'])[(g.game_id + i) % 15 + 1],
       g.game_id
FROM game g
CROSS JOIN generate_series(0, 9) AS i;

-- ---------------------------------------------------------------- LocalizationTask
-- Each section is localized into 2 languages. Every (section, language) gets a
-- translation task; about 60% also get a review task.
WITH pairs AS (
    SELECT s.section_id, (s.section_id * 3 + k * 7) % 20 + 1 AS language_id
    FROM GameSection s
    CROSS JOIN generate_series(0, 1) AS k
)
INSERT INTO LocalizationTask (task_type, status, due_date, section_id, language_id)
SELECT x.task_type::tasktype,
       (ARRAY['not_started','in_progress','in_review','done'])[1 + floor(random() * 4)::int]::taskstatus,
       DATE '2026-01-01' + floor(random() * 400)::int,
       x.section_id,
       x.language_id
FROM (
    SELECT 'translation' AS task_type, section_id, language_id FROM pairs
    UNION ALL
    -- random() sits directly on the pairs scan, so it is evaluated once per row
    SELECT 'review', section_id, language_id FROM pairs WHERE random() < 0.6
) AS x;

-- ---------------------------------------------------------------- assigned_to
-- Rules baked into the data (the schema can't enforce them):
--   * a translator only gets tasks in a language they speak
--   * review goes only to native speakers, and never to translator_id
--     divisible by 3 (a translation-only group), so the "does both roles" query
--     has something to filter out
INSERT INTO assigned_to (task_id, translator_id)
SELECT t.task_id, pick.translator_id
FROM LocalizationTask t
CROSS JOIN LATERAL (
    SELECT sp.translator_id
    FROM speaks sp
    WHERE sp.language_id = t.language_id
      AND (t.task_type = 'translation'
           OR (sp.proficiency_level = 'native' AND sp.translator_id % 3 <> 0))
    ORDER BY random()
    LIMIT 1
) AS pick;

-- ---------------------------------------------------------------- expressed_in
-- About 60% of (term, language) pairs are translated, so ~40% are gaps for the
-- outer-join query. The translated text is a PLACEHOLDER, not a real translation.
INSERT INTO expressed_in (term_id, language_id, translated_term)
SELECT gt.term_id, l.language_id, gt.original_term || ' [' || l.language_code || ']'
FROM GlossaryTerm gt
CROSS JOIN language l
WHERE random() < 0.6;

-- ---------------------------------------------------------------- sanity checks
SELECT 'client' AS tbl, count(*) FROM client
UNION ALL SELECT 'language', count(*) FROM language
UNION ALL SELECT 'translator', count(*) FROM translator
UNION ALL SELECT 'speaks', count(*) FROM speaks
UNION ALL SELECT 'game', count(*) FROM game
UNION ALL SELECT 'GameSection', count(*) FROM GameSection
UNION ALL SELECT 'GlossaryTerm', count(*) FROM GlossaryTerm
UNION ALL SELECT 'LocalizationTask', count(*) FROM LocalizationTask
UNION ALL SELECT 'assigned_to', count(*) FROM assigned_to
UNION ALL SELECT 'expressed_in', count(*) FROM expressed_in;

-- Should return 0 rows: nobody is assigned to a language they don't speak.
SELECT a.task_id, a.translator_id
FROM assigned_to a
JOIN LocalizationTask t ON t.task_id = a.task_id
LEFT JOIN speaks sp ON sp.translator_id = a.translator_id AND sp.language_id = t.language_id
WHERE sp.translator_id IS NULL;
