"""
run_queries.py - run every query in queries.sql and print the results.

queries.sql is split on lines that start with "-- name:", so each block is
printed with the question it answers.

Run:  python run_queries.py
"""
import os
import re
import sqlite3

DB_PATH = "league.db"
QUERIES_PATH = "queries.sql"


def load_queries():
    """Return a list of (question, sql) pairs read from queries.sql."""
    with open(QUERIES_PATH, encoding="utf-8") as handle:
        text = handle.read()
    blocks = re.split(r"^-- name:\s*", text, flags=re.MULTILINE)[1:]
    queries = []
    for block in blocks:
        question, _, sql = block.partition("\n")
        queries.append((question.strip(), sql.strip()))
    return queries


def main():
    if not os.path.exists(DB_PATH):
        raise SystemExit("league.db not found - run: python build_db.py")

    connection = sqlite3.connect(DB_PATH)
    for number, (question, sql) in enumerate(load_queries(), start=1):
        cursor = connection.execute(sql)
        columns = [column[0] for column in cursor.description]
        rows = cursor.fetchall()

        print(f"\n{'=' * 78}\n{number}. {question}\n{'=' * 78}")
        print(" | ".join(columns))
        for row in rows:
            print(" | ".join("" if value is None else str(value) for value in row))
    connection.close()


if __name__ == "__main__":
    main()
