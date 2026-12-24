-- Find all translators who have been assigned at least one translation task and at least one review task, and have worked on at least 3 different games in total. Report the translator ID, name, email, and the number of tasks each has done.

SELECT t.translator_ID, t.name, t.email, count(lt.task_id)
FROM Translator t
JOIN Assigned_To a ON t.translator_id = a.translator_id
JOIN LocalizationTask lt ON lt.task_id = a.task_id
JOIN GameSection gs ON lt.section_id = gs.section_id
GROUP BY t.translator_ID
HAVING count(distinct gs.game_id) >= 3 AND count(*) FILTER (WHERE lt.task_type = 'translation') > 0 AND count(*) FILTER (WHERE lt.task_type = 'review') > 0;
