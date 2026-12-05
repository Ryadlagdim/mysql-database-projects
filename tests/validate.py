"""Validate the library schema and queries against SQLite.

The MySQL-specific bits (AUTO_INCREMENT, DATEDIFF, ...) are translated on the
fly so the same SQL logic is actually executed and checked, not just eyeballed.
"""

import os
import re
import sqlite3

BASE = os.path.join(os.path.dirname(__file__), "..", "library")


def translate(sql):
    sql = re.sub(r"CREATE DATABASE[^;]*;", "", sql, flags=re.I | re.S)
    sql = re.sub(r"USE\s+\w+;", "", sql, flags=re.I)
    sql = sql.replace("INT AUTO_INCREMENT PRIMARY KEY", "INTEGER PRIMARY KEY AUTOINCREMENT")
    sql = sql.replace("DEFAULT (CURRENT_DATE)", "DEFAULT (date('now'))")
    sql = re.sub(r"\bSMALLINT\b|\bINT\b", "INTEGER", sql)
    sql = re.sub(r"VARCHAR\(\d+\)", "TEXT", sql)
    sql = sql.replace("DATEDIFF(CURDATE(), l.due_on)", "CAST(julianday('now') - julianday(l.due_on) AS INTEGER)")
    sql = sql.replace("CURDATE()", "date('now')")
    return sql


def main():
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")

    schema = translate(open(os.path.join(BASE, "schema.sql")).read())
    schema = re.sub(r"^\s*,?\s*INDEX\b.*$", "", schema, flags=re.M)  # sqlite: no inline INDEX
    schema = re.sub(r",\s*\)", ")", schema)  # trailing comma left by removed INDEX lines
    conn.executescript(schema)

    seed = translate(open(os.path.join(BASE, "seed.sql")).read())
    conn.executescript(seed)

    queries = translate(open(os.path.join(BASE, "queries.sql")).read()).split(";")
    ran = 0
    for chunk in queries:
        stmt = chunk.strip()
        if not stmt or stmt.startswith("--"):
            # Keep only the SQL after any leading comments.
            lines = [ln for ln in chunk.splitlines() if not ln.strip().startswith("--")]
            stmt = "\n".join(lines).strip()
            if not stmt:
                continue
        rows = conn.execute(stmt).fetchall()
        ran += 1
        print(f"query {ran}: {len(rows)} rows")

    # Assertions on known seed data.
    open_loans = conn.execute(
        "SELECT COUNT(*) FROM loans WHERE returned_on IS NULL"
    ).fetchone()[0]
    assert open_loans == 3, f"expected 3 open loans, got {open_loans}"

    top_author = conn.execute(
        """SELECT a.full_name FROM loans l
           JOIN books b ON b.book_id = l.book_id
           JOIN authors a ON a.author_id = b.author_id
           GROUP BY a.full_name ORDER BY COUNT(*) DESC LIMIT 1"""
    ).fetchone()[0]
    assert top_author in ("Victor Hugo", "Tahar Ben Jelloun"), top_author

    # Foreign keys actually enforced.
    try:
        conn.execute("INSERT INTO loans (book_id, member_id, loaned_on, due_on) VALUES (999, 1, '2026-01-01', '2026-01-10')")
        raise AssertionError("foreign key violation was accepted")
    except sqlite3.IntegrityError:
        pass

    print(f"\nOK: {ran} queries ran, seed data checks passed, FK enforcement verified")


if __name__ == "__main__":
    main()
