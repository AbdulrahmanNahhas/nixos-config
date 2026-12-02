import json
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from pathlib import Path

import database as db

EXAMPLE = {
    "kind": "decision", "title": "FTS and SQLite", "content": "Use the SQLite backup interface.",
    "provenance": "user", "project": "amber", "tags": ["Storage", "storage"],
}


class MemoryTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.path = self.root / "memory.sqlite3"

    def test_create_search_update_archive_delete(self):
        with db.connect(self.path) as conn:
            record = db.create(conn, EXAMPLE)
            memory_id = record["id"]
            self.assertEqual(["storage"], record["tags"])
            self.assertEqual(memory_id, db.search(conn, "sqlite", tag="STORAGE", project="amber")[0]["id"])
            self.assertEqual([], db.search(conn, "SQLite NOT arbitrary"))
            self.assertEqual([], db.search(conn, "SQLite", namespace="different"))
            revised = db.update(conn, memory_id, 1, {"title": "FTS", "content": "Use a transaction."})
            self.assertEqual(2, revised["version"])
            self.assertEqual([], db.search(conn, "sqlite"))
            self.assertEqual(memory_id, db.search(conn, "transaction")[0]["id"])
            self.assertEqual([2, 1], [item["version"] for item in db.history(conn, memory_id)])
            self.assertEqual([1], [item["version"] for item in db.history(conn, memory_id, 1, 2)])
            with self.assertRaisesRegex(db.MemoryError, "changed"):
                db.update(conn, memory_id, 1, {"title": "stale write"})
            db.update(conn, memory_id, 2, status="archived")
            self.assertEqual([], db.search(conn))
            self.assertEqual(memory_id, db.search(conn, status="archived")[0]["id"])
            db.update(conn, memory_id, 3, status="active")
            db.delete(conn, memory_id, 4)
            self.assertEqual([], db.search(conn, "transaction"))
            self.assertEqual(0, conn.execute("SELECT count(*) FROM revisions").fetchone()[0])
            self.assertEqual("ok", db.health(conn)["integrity"])
            self.assertTrue(db.checkpoint(conn))

    def test_boundaries_and_verification(self):
        with db.connect(self.path) as conn:
            for changes in ({"sources": "url"}, {"status": "active"}, {"confidence": True},
                            {"verification": "verified"}, {"title": "x" * 161}):
                with self.assertRaises(db.MemoryError):
                    db.create(conn, EXAMPLE | changes)
            with self.assertRaises(db.MemoryError):
                db.search(conn, "!!!")
            with self.assertRaises(db.MemoryError):
                db.search(conn, limit=51)
            record = db.create(conn, EXAMPLE | {
                "verification": "verified", "verified_at": "2026-12-01",
                "sources": [{"reference": "https://sqlite.org/backup.html", "note": "Upstream docs"}],
            })
            revised = db.update(conn, record["id"], 1, {"content": "Recheck the claim."})
            self.assertEqual("unverified", revised["verification"])
            self.assertIsNone(revised["verified_at"])

    def test_export_backup_restore_and_permissions(self):
        snapshot = self.root / "backup.sqlite3"
        export = self.root / "export.json"
        restored = self.root / "restored.sqlite3"
        with db.connect(self.path) as conn, db.connect(self.path) as second:
            record = db.create(second, EXAMPLE)
            db.backup(conn, snapshot)
            db.export(conn, export)
            self.assertEqual(record, json.loads(export.read_text())["records"][0]["history"][0])
            with self.assertRaises(FileExistsError):
                db.export(conn, export)
        db.restore(snapshot, restored)
        with db.connect(restored) as conn:
            self.assertEqual(record, db.get(conn, record["id"]))
            self.assertEqual(1, db.health(conn)["records"])
        with self.assertRaises(FileExistsError):
            db.restore(snapshot, restored)
        for file in (self.path, snapshot, export, restored):
            self.assertEqual(0o600, file.stat().st_mode & 0o777)
        snapshot.chmod(0o644)
        with self.assertRaises(db.MemoryError):
            db.restore(snapshot, self.root / "other.sqlite3")
        symlink = self.root / "link.sqlite3"
        symlink.symlink_to(self.path)
        with self.assertRaises(db.MemoryError), db.connect(symlink):
            self.fail("symlink was accepted")

    def test_migration_foreign_database_and_unicode(self):
        with db.connect(self.path) as conn:
            self.assertEqual(db.SCHEMA_VERSION, conn.execute("PRAGMA user_version").fetchone()[0])
            db.create(conn, EXAMPLE | {"title": "ذاكرة أمبر"})
            self.assertEqual("ذاكرة أمبر", db.search(conn, "ذاكرة")[0]["title"])
        foreign = self.root / "other.sqlite3"
        with closing(sqlite3.connect(foreign)) as conn:
            conn.execute("CREATE TABLE unrelated(a INTEGER)")
        os.chmod(foreign, 0o600)
        with self.assertRaisesRegex(db.MemoryError, "not an Amber"), db.connect(foreign):
            self.fail("foreign database was accepted")

    def test_concurrent_initialization_and_writes(self):
        def write(number):
            with db.connect(self.path) as conn:
                return db.create(conn, EXAMPLE | {"title": f"Concurrent {number}"})["id"]

        with ThreadPoolExecutor(max_workers=8) as pool:
            self.assertEqual(24, len(set(pool.map(write, range(24)))))
        with db.connect(self.path) as conn:
            self.assertEqual(24, db.health(conn)["records"])

    def test_cli_delete_requires_matching_confirmation_and_version(self):
        script = Path(db.__file__).with_name("cli.py")

        def cli(*args, data=None):
            return subprocess.run(
                [sys.executable, str(script), "--database", str(self.path), *args],
                input=data, text=True, capture_output=True, check=False,
            )

        result = cli("create", data=json.dumps(EXAMPLE))
        self.assertEqual(0, result.returncode, result.stderr)
        memory_id = json.loads(result.stdout)["id"]
        self.assertEqual(1, cli("delete", memory_id, "--version", "1", "--confirm", "other").returncode)
        self.assertEqual(1, cli("delete", memory_id, "--version", "2", "--confirm", memory_id).returncode)
        self.assertEqual(0, cli("delete", memory_id, "--version", "1", "--confirm", memory_id).returncode)
        self.assertEqual(1, cli("get", memory_id).returncode)
