# Egyptian Premier League in SQL

A small SQL project: take one season of Egyptian Premier League results, load it into
SQLite, and answer ten questions about it with queries instead of pandas.

![The 2024-25 league table rebuilt from 153 results by one SQL query](league_table.png)

*The table query 4 returns, rendered: eighteen teams, 153 matches, points and goal difference.*

It is here to show the SQL side of the toolkit - `CASE`, `UNION ALL`, common table
expressions, aggregates and subqueries - on data where the answers can be checked by hand.

## The data

The 2024-25 Egyptian Premier League regular stage: 18 teams, every pair met once,
**153 matches**, from [RSSSF](https://www.rsssf.org/tablese/egy2025.html). The CSV in
`data/` is the same file used in my other project,
[egyptian-premier-league-stats](https://github.com/Kareem-mahmoud-A/egyptian-premier-league-stats),
which does the pandas and charting version of the same season.

## How to run it

Windows, macOS or Linux. No packages to install - everything is in the Python
standard library, including SQLite.

```
python build_db.py
python run_queries.py
```

`build_db.py` creates `league.db` from the CSV. `run_queries.py` runs every query in
`queries.sql` and prints the results with the question above each one.

## The tables

```
teams     team_id, name
matches   match_id, home_team_id, away_team_id, home_goals, away_goals
results   a view: matches joined back to team names, plus total_goals and outcome
```

Splitting teams out of the matches table is the point of the exercise: the match rows
store ids, and the `results` view puts the names back.

## The ten questions in `queries.sql`

1. How many matches and goals in total
2. Match outcomes (home win / draw / away win, with percentages)
3. Goals per match, grouped
4. The league table, built from the results
5. Points won at home and away, per team
6. Biggest home wins
7. Biggest away wins
8. Highest-scoring matches
9. Clean sheets per team
10. Each team's record against the top three

## What the queries show

```
matches | home_goals | away_goals | total_goals
153     | 166        | 149        | 315

outcome  | matches | percent
home win | 57      | 37.3
away win | 49      | 32.0
draw     | 47      | 30.7
```

The league table query rebuilds the official table exactly (Pyramids 42, Al Ahly 39,
Zamalek 32), which is a good check that the loading code is right.

## Notes

- `queries.sql` is a plain `.sql` file that can also be pasted into DB Browser for SQLite
  or the `sqlite3` command line; `run_queries.py` only exists to run all ten at once.
- Each query is written the long way on purpose (no window functions), so every line can
  be explained.
