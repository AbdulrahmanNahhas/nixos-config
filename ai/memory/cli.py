"""Local operator interface. Record payloads are read from standard input."""

import argparse
import json
import sqlite3
import sys
from pathlib import Path

import database as db


def stdin_record():
    data = sys.stdin.buffer.read(256 * 1024 + 1)
    if len(data) > 256 * 1024:
        raise db.MemoryError("JSON input exceeds 256 KiB")
    return json.loads(data)


def parser():
    cli = argparse.ArgumentParser(description="Maintain local Amber Memory records")
    cli.add_argument("--database", type=Path, default=db.default_path())
    commands = cli.add_subparsers(dest="command", required=True)
    for name in ("search", "list"):
        command = commands.add_parser(name)
        if name == "search":
            command.add_argument("query")
        for field in ("namespace", "project", "kind", "tag", "verification", "updated-since"):
            command.add_argument(f"--{field}")
        command.add_argument("--status", choices=db.STATUSES, default="active")
        command.add_argument("--limit", type=int, default=10)
        command.add_argument("--offset", type=int, default=0)

    commands.add_parser("create", help="Create from a JSON object on stdin")
    for name in ("get", "update", "archive", "unarchive", "delete", "history"):
        command = commands.add_parser(name)
        command.add_argument("id")
        if name in ("update", "archive", "unarchive", "delete"):
            command.add_argument("--version", type=int, required=True)
        if name == "delete":
            command.add_argument("--confirm", required=True, help="Repeat the exact record UUID")
        if name == "history":
            command.add_argument("--limit", type=int, default=5)
            command.add_argument("--before-version", type=int)

    for name in ("backup", "export"):
        commands.add_parser(name).add_argument("destination", type=Path)
    commands.add_parser("restore").add_argument("source", type=Path)
    commands.add_parser("health")
    return cli


def run(args):
    command = args.pop("command")
    database = args.pop("database")
    if command == "restore":
        db.restore(args["source"], database)
        return {"restored": str(database)}
    if command == "delete" and args["confirm"] != args["id"]:
        raise db.MemoryError("Confirmation must match the record UUID")
    with db.connect(database) as conn:
        if command in ("search", "list"):
            return db.search(conn, **args)
        if command == "get":
            return db.get(conn, args["id"])
        if command == "history":
            return db.history(conn, args["id"], args["limit"], args["before_version"])
        if command == "create":
            return db.create(conn, stdin_record())
        if command == "update":
            return db.update(conn, args["id"], args["version"], stdin_record())
        if command in ("archive", "unarchive"):
            status = "archived" if command == "archive" else "active"
            return db.update(conn, args["id"], args["version"], status=status)
        if command == "delete":
            db.delete(conn, args["id"], args["version"])
            return {"deleted": args["id"], "wal_truncated": db.checkpoint(conn)}
        if command == "health":
            return db.health(conn)
        if command == "backup":
            db.backup(conn, args["destination"])
        elif command == "export":
            db.export(conn, args["destination"])
        else:
            raise AssertionError(command)
        return {"saved_to": str(args["destination"])}


def main():
    try:
        result = run(vars(parser().parse_args()))
    except (ValueError, sqlite3.Error, OSError) as exc:
        print(f"amber-memory: {exc}", file=sys.stderr)
        return 1
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
