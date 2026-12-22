"""
build_db.py - turn the match CSV into a small SQLite database.

Two tables and one view:
  teams    one row per team
  matches  one row per match, with team names replaced by team ids
  results  a view that joins matches back to team names and adds the outcome

Run:  python build_db.py
Out:  league.db
"""
import csv
import os
import sqlite3

CSV_PATH = os.path.join("data", "league_2024_25.csv")
DB_PATH = "league.db"

SCHEMA = """
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS teams;
DROP VIEW IF EXISTS results;

CREATE TABLE teams (
    team_id  INTEGER PRIMARY KEY,
    name     TEXT NOT NULL UNIQUE
);

CREATE TABLE matches (
    match_id     INTEGER PRIMARY KEY,
    home_team_id INTEGER NOT NULL REFERENCES teams(team_id),
    away_team_id INTEGER NOT NULL REFERENCES teams(team_id),
    home_goals   INTEGER NOT NULL,
    away_goals   INTEGER NOT NULL
);

CREATE VIEW results AS
SELECT
    m.match_id,
    h.name AS home_team,
    a.name AS away_team,
    m.home_goals,
    m.away_goals,
    m.home_goals + m.away_goals AS total_goals,
    CASE
        WHEN m.home_goals > m.away_goals THEN 'home win'
        WHEN m.home_goals < m.away_goals THEN 'away win'
        ELSE 'draw'
    END AS outcome
FROM matches m
JOIN teams h ON h.team_id = m.home_team_id
JOIN teams a ON a.team_id = m.away_team_id;
"""


def main():
    with open(CSV_PATH, newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))

    names = sorted({row["home_team"] for row in rows} | {row["away_team"] for row in rows})
    team_id = {name: index + 1 for index, name in enumerate(names)}

    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)
    connection = sqlite3.connect(DB_PATH)
    connection.executescript(SCHEMA)

    connection.executemany(
        "INSERT INTO teams (team_id, name) VALUES (?, ?)",
        [(team_id[name], name) for name in names],
    )
    connection.executemany(
        """INSERT INTO matches (home_team_id, away_team_id, home_goals, away_goals)
           VALUES (?, ?, ?, ?)""",
        [
            (
                team_id[row["home_team"]],
                team_id[row["away_team"]],
                int(row["home_goals"]),
                int(row["away_goals"]),
            )
            for row in rows
        ],
    )
    connection.commit()

    match_count = connection.execute("SELECT COUNT(*) FROM matches").fetchone()[0]
    team_count = connection.execute("SELECT COUNT(*) FROM teams").fetchone()[0]
    connection.close()
    print(f"built {DB_PATH}: {team_count} teams, {match_count} matches")


if __name__ == "__main__":
    main()
