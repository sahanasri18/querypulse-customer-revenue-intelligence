"""Initialize the disposable MySQL database used by CI tests."""
from __future__ import annotations

import os
from pathlib import Path

import pymysql


ROOT = Path(__file__).resolve().parents[1]


def execute_file(connection, path: Path) -> None:
    source = path.read_text(encoding="utf-8")
    for chunk in source.split(";"):
        lines = [
            line for line in chunk.splitlines()
            if not line.lstrip().startswith("--")
        ]
        statement = "\n".join(lines).strip()
        if statement:
            with connection.cursor() as cursor:
                cursor.execute(statement)


def main() -> None:
    connection = pymysql.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        port=int(os.getenv("MYSQL_PORT", "3306")),
        user=os.getenv("MYSQL_USER", "root"),
        password=os.getenv("MYSQL_PASSWORD", "querypulse_test"),
        autocommit=True,
    )
    try:
        execute_file(connection, ROOT / "database" / "schema.sql")
        execute_file(connection, ROOT / "database" / "seed.sql")
    finally:
        connection.close()


if __name__ == "__main__":
    main()
