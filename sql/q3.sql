-- Find every game whose total word count across all sections is above the average total word count per game. Report the game title, the client's name, and the game's total word count.

SELECT Game.title, Client.name, sum(gs.word_count)
FROM Game
JOIN Client ON Game.client_id = Client.client_id
JOIN GameSection gs ON Game.game_id = gs.game_id
GROUP BY Game.game_id, Client.client_id
HAVING sum(gs.word_count) >
	(SELECT avg(total)
	FROM (SELECT sum(gs.word_count) AS total
		FROM GameSection gs
		GROUP BY gs.game_id));
