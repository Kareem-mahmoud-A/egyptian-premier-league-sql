-- queries.sql - ten questions about the 2025-26 Egyptian Premier League, in SQL.
-- Each block starts with "-- name:" so run_queries.py can label the output.

-- name: How many matches and goals in total
SELECT COUNT(*)         AS matches,
       SUM(home_goals)  AS home_goals,
       SUM(away_goals)  AS away_goals,
       SUM(total_goals) AS total_goals
FROM results;

-- name: Match outcomes
SELECT outcome,
       COUNT(*) AS matches,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM results), 1) AS percent
FROM results
GROUP BY outcome
ORDER BY matches DESC;

-- name: Goals per match, grouped
SELECT total_goals, COUNT(*) AS matches
FROM results
GROUP BY total_goals
ORDER BY total_goals;

-- name: The league table, built from the results
WITH team_matches AS (
    SELECT home_team AS team, home_goals AS scored, away_goals AS conceded FROM results
    UNION ALL
    SELECT away_team AS team, away_goals AS scored, home_goals AS conceded FROM results
)
SELECT team,
       COUNT(*)                    AS played,
       SUM(scored > conceded)      AS wins,
       SUM(scored = conceded)      AS draws,
       SUM(scored < conceded)      AS losses,
       SUM(scored)                 AS goals_for,
       SUM(conceded)               AS goals_against,
       SUM(scored) - SUM(conceded) AS goal_difference,
       SUM(CASE WHEN scored > conceded THEN 3
                WHEN scored = conceded THEN 1
                ELSE 0 END)        AS points
FROM team_matches
GROUP BY team
ORDER BY points DESC, goal_difference DESC, goals_for DESC;

-- name: Points won at home and away, per team
WITH team_matches AS (
    SELECT home_team AS team, 'home' AS venue,
           CASE WHEN home_goals > away_goals THEN 3
                WHEN home_goals = away_goals THEN 1
                ELSE 0 END AS points
    FROM results
    UNION ALL
    SELECT away_team AS team, 'away' AS venue,
           CASE WHEN away_goals > home_goals THEN 3
                WHEN away_goals = home_goals THEN 1
                ELSE 0 END AS points
    FROM results
)
SELECT team,
       SUM(CASE WHEN venue = 'home' THEN points ELSE 0 END) AS home_points,
       SUM(CASE WHEN venue = 'away' THEN points ELSE 0 END) AS away_points,
       SUM(CASE WHEN venue = 'home' THEN points ELSE 0 END)
         - SUM(CASE WHEN venue = 'away' THEN points ELSE 0 END) AS home_minus_away
FROM team_matches
GROUP BY team
ORDER BY home_minus_away DESC;

-- name: Biggest home wins
SELECT home_team, away_team, home_goals, away_goals,
       home_goals - away_goals AS margin
FROM results
WHERE home_goals > away_goals
ORDER BY margin DESC, home_goals DESC
LIMIT 5;

-- name: Biggest away wins
SELECT home_team, away_team, home_goals, away_goals,
       away_goals - home_goals AS margin
FROM results
WHERE away_goals > home_goals
ORDER BY margin DESC, away_goals DESC
LIMIT 5;

-- name: Highest-scoring matches
SELECT home_team, away_team, home_goals, away_goals, total_goals
FROM results
ORDER BY total_goals DESC, home_goals DESC
LIMIT 5;

-- name: Clean sheets per team
WITH team_matches AS (
    SELECT home_team AS team, away_goals AS conceded FROM results
    UNION ALL
    SELECT away_team AS team, home_goals AS conceded FROM results
)
SELECT team, SUM(conceded = 0) AS clean_sheets
FROM team_matches
GROUP BY team
ORDER BY clean_sheets DESC, team;

-- name: Each team's record against the top three
WITH all_matches AS (
    SELECT home_team AS team, away_team AS opponent,
           home_goals AS scored, away_goals AS conceded FROM results
    UNION ALL
    SELECT away_team AS team, home_team AS opponent,
           away_goals AS scored, home_goals AS conceded FROM results
),
top_three AS (
    SELECT team
    FROM all_matches
    GROUP BY team
    ORDER BY SUM(CASE WHEN scored > conceded THEN 3
                      WHEN scored = conceded THEN 1
                      ELSE 0 END) DESC
    LIMIT 3
)
SELECT team,
       COUNT(*)               AS matches_vs_top_three,
       SUM(scored > conceded) AS wins,
       SUM(scored = conceded) AS draws,
       SUM(scored < conceded) AS losses
FROM all_matches
WHERE opponent IN (SELECT team FROM top_three)
  AND team NOT IN (SELECT team FROM top_three)
GROUP BY team
ORDER BY wins DESC, losses ASC;
