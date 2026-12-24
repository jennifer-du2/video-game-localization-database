-- For each language, find how many glossary terms have not been translated into that language, counting only terms from games that have at least one localization task in that language. Report the language code, the number of untranslated terms, and the number of games affected.

SELECT l.language_code, count(distinct gt.term_id), count(distinct gt.game_id)
FROM GlossaryTerm gt
CROSS JOIN Language l
JOIN LocalizationTask lt ON l.language_id = lt.language_id
JOIN GameSection gs ON gs.section_id = lt.section_id
LEFT JOIN Expressed_In e ON gt.term_id = e.term_id AND l.language_id = e.language_id
WHERE translated_term IS NULL AND gs.game_id = gt.game_id
GROUP BY l.language_id;
