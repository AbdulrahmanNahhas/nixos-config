"""Storage and validation shared by both Amber Memory interfaces."""

import json
import math
import os
import re
import sqlite3
import stat
from contextlib import contextmanager
from datetime import date, datetime, timezone
from pathlib import Path
from time import monotonic, sleep
from uuid import UUID, uuid4

APP_ID = 0x414D4252
MIGRATIONS = Path(__file__).with_name("migrations")
SCHEMA_VERSION = 1
KINDS = (
    "fact", "preference", "decision", "research", "solution", "lesson",
    "project", "evaluation", "media", "progress", "problem",
)
PROVENANCE = ("user", "external", "observation", "inference")
VERIFICATION = ("unverified", "verified", "disputed")
STATUSES = ("active", "archived")
FIELDS = (
    "namespace", "project", "kind", "title", "content", "tags", "sources",
    "provenance", "verification", "confidence", "verified_at", "review_on",
)
DEFAULTS = {
    "namespace": "general", "project": "", "tags": [], "sources": [],
    "verification": "unverified", "confidence": None, "verified_at": None,
    "review_on": None,
}


class MemoryError(ValueError):
    """Invalid or conflicting operation."""


def default_path():
    root = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    return Path(os.environ.get("AMBER_MEMORY_DB") or root / "amber-atelier/memory.sqlite3")


def private_path(path, *, create_parent=False):
    path = Path(path).expanduser()
    if not path.is_absolute():
        raise MemoryError("Use an absolute database or output path")
    if create_parent:
        path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    metadata = path.parent.lstat()
    if not stat.S_ISDIR(metadata.st_mode) or metadata.st_uid != os.getuid() or metadata.st_mode & 0o077:
        raise MemoryError("The immediate parent must be an owned private directory (0700)")
    return path


def check_file(path):
    metadata = path.lstat()
    if (not stat.S_ISREG(metadata.st_mode) or metadata.st_uid != os.getuid()
            or metadata.st_mode & 0o077 or metadata.st_nlink != 1):
        raise MemoryError("Expected an owned private regular file with one link (0600)")


@contextmanager
def new_output(path):
    path = private_path(path, create_parent=True)
    fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    os.close(fd)
    try:
        yield path
    except BaseException:
        path.unlink(missing_ok=True)
        raise


def migrate(conn):
    app_id = conn.execute("PRAGMA application_id").fetchone()[0]
    version = conn.execute("PRAGMA user_version").fetchone()[0]
    if app_id == APP_ID and version == SCHEMA_VERSION:
        return
    with transaction(conn):
        app_id = conn.execute("PRAGMA application_id").fetchone()[0]
        version = conn.execute("PRAGMA user_version").fetchone()[0]
        if app_id != APP_ID and (app_id != 0 or version != 0 or conn.execute(
            "SELECT name FROM sqlite_schema LIMIT 1"
        ).fetchone()):
            raise MemoryError("This is not an Amber Memory database")
        if not 0 <= version <= SCHEMA_VERSION:
            raise MemoryError("Unsupported database schema version")
        for number in range(version + 1, SCHEMA_VERSION + 1):
            script = (MIGRATIONS / f"{number:03}.sql").read_text(encoding="utf-8")
            statement = ""
            for line in script.splitlines(keepends=True):
                statement += line
                if sqlite3.complete_statement(statement):
                    conn.execute(statement)
                    statement = ""
            if statement.strip():
                raise MemoryError("Incomplete migration")
            conn.execute(f"PRAGMA user_version = {number}")
        conn.execute(f"PRAGMA application_id = {APP_ID}")


@contextmanager
def transaction(conn):
    conn.execute("BEGIN IMMEDIATE")
    try:
        yield
        conn.commit()
    except BaseException:
        conn.rollback()
        raise


def enable_wal(conn):
    # SQLite's journal-mode transition can return BUSY immediately in spite of
    # busy_timeout when several clients open a fresh or freshly restored file.
    deadline = monotonic() + 5
    while True:
        try:
            if conn.execute("PRAGMA journal_mode").fetchone()[0] == "wal":
                return
            if conn.execute("PRAGMA journal_mode = WAL").fetchone()[0] != "wal":
                raise MemoryError("WAL is unavailable; use local storage")
            return
        except sqlite3.OperationalError as exc:
            if exc.sqlite_errorcode != sqlite3.SQLITE_BUSY or monotonic() >= deadline:
                raise
            sleep(0.025)


@contextmanager
def connect(path=None):
    if sqlite3.sqlite_version_info < (3, 42, 0):
        raise MemoryError("Amber Memory requires SQLite 3.42 or newer")
    path = private_path(path if path is not None else default_path(), create_parent=True)
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    except FileExistsError:
        pass
    else:
        os.close(fd)
    for candidate in (path, Path(f"{path}-wal"), Path(f"{path}-shm")):
        try:
            check_file(candidate)
        except FileNotFoundError:
            if candidate == path:
                raise
    conn = sqlite3.connect(path.as_uri() + "?mode=rw", uri=True, timeout=5)
    try:
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("PRAGMA secure_delete = ON")
        migrate(conn)
        enable_wal(conn)
        yield conn
    finally:
        conn.close()


def timestamp():
    return datetime.now(timezone.utc).isoformat(timespec="microseconds")


def text(value, field, limit, *, empty=False):
    if not isinstance(value, str) or "\x00" in value or len(value) > limit:
        raise MemoryError(f"{field} must be text of at most {limit} characters")
    value = value.strip()
    if not value and not empty:
        raise MemoryError(f"{field} is required")
    return value


def choice(value, field, choices):
    if value not in choices:
        raise MemoryError(f"{field} must be one of: {', '.join(choices)}")
    return value


def iso_date(value, field):
    if value is not None:
        try:
            if date.fromisoformat(value).isoformat() != value:
                raise ValueError
        except (ValueError, TypeError):
            raise MemoryError(f"{field} must be YYYY-MM-DD") from None
    return value


def tags_or_sources(values, field):
    if not isinstance(values, list) or len(values) > 20:
        raise MemoryError(f"{field} must be a list of at most 20 entries")
    if field == "tags":
        return sorted({text(value, "tag", 64).casefold() for value in values})
    result = []
    for value in values:
        if not isinstance(value, dict) or set(value) != {"reference", "note"}:
            raise MemoryError("Each source needs a reference and note")
        result.append({
            "reference": text(value["reference"], "source reference", 1024),
            "note": text(value["note"], "source note", 512, empty=True),
        })
    return result


def validated(fields):
    record = DEFAULTS | fields
    for field in ("kind", "title", "content", "provenance"):
        if field not in record:
            raise MemoryError(f"{field} is required")
    confidence = record["confidence"]
    if confidence is not None and (
        type(confidence) not in (int, float) or not 0 <= confidence <= 1
        or not math.isfinite(confidence)
    ):
        raise MemoryError("confidence must be between 0 and 1")
    record["namespace"] = text(record["namespace"], "namespace", 64)
    record["project"] = text(record["project"], "project", 120, empty=True)
    record["title"] = text(record["title"], "title", 160)
    record["content"] = text(record["content"], "content", 8000)
    record["kind"] = choice(record["kind"], "kind", KINDS)
    record["provenance"] = choice(record["provenance"], "provenance", PROVENANCE)
    record["verification"] = choice(record["verification"], "verification", VERIFICATION)
    record["review_on"] = iso_date(record["review_on"], "review_on")
    record["verified_at"] = iso_date(record["verified_at"], "verified_at")
    for field in ("tags", "sources"):
        record[field] = tags_or_sources(record[field], field)
    if record["verification"] == "verified":
        if (not record["sources"] or not record["verified_at"]
                or record["provenance"] == "inference"):
            raise MemoryError("Verified records need sources, a verification date and non-inferred provenance")
    elif record["verified_at"] is not None:
        raise MemoryError("verified_at requires verified status")
    return record


def payload(value):
    if not isinstance(value, dict) or not value or set(value).difference(FIELDS):
        raise MemoryError("Provide a nonempty object of supported record fields")
    return value


def encode(record):
    return [json.dumps(record[field], ensure_ascii=False) if field in ("tags", "sources")
            else record[field] for field in FIELDS]


def decoded(row):
    record = dict(row)
    for field in ("tags", "sources"):
        if field in record:
            record[field] = json.loads(record[field])
    return record


def record_id(value):
    try:
        if not isinstance(value, str) or str(UUID(value)) != value:
            raise ValueError
    except ValueError:
        raise MemoryError("Use the full canonical memory UUID") from None
    return value


def get(conn, memory_id):
    row = conn.execute("SELECT * FROM memories WHERE id = ?", (record_id(memory_id),)).fetchone()
    if row is None:
        raise MemoryError("Memory not found")
    return decoded(row)


def snapshot(conn, record):
    conn.execute(
        "INSERT INTO revisions VALUES (?, ?, ?)",
        (record["id"], record["version"], json.dumps(record, ensure_ascii=False)),
    )


def create(conn, fields):
    record = validated(payload(fields))
    memory_id = str(uuid4())
    now = timestamp()
    with transaction(conn):
        conn.execute(
            f"INSERT INTO memories(id, {', '.join(FIELDS)}, created_at, updated_at, status, version) "
            f"VALUES (?, {', '.join('?' for _ in FIELDS)}, ?, ?, 'active', 1)",
            (memory_id, *encode(record), now, now),
        )
        saved = get(conn, memory_id)
        snapshot(conn, saved)
    return saved


def check_version(record, expected_version):
    if type(expected_version) is not int or expected_version < 1:
        raise MemoryError("expected_version must be a positive integer")
    if record["version"] != expected_version:
        raise MemoryError("Record changed; retrieve it again before retrying")


def update(conn, memory_id, expected_version, changes=None, *, status=None):
    if status is not None:
        choice(status, "status", STATUSES)
    else:
        payload(changes)
    with transaction(conn):
        current = get(conn, memory_id)
        check_version(current, expected_version)
        before = {field: current[field] for field in FIELDS}
        changes = changes or {}
        evidence = {"title", "content", "sources", "provenance"}
        if evidence.intersection(changes) and not {"verification", "verified_at"}.intersection(changes):
            changes = changes | {"verification": "unverified", "verified_at": None}
        record = validated(before | changes)
        status = status or current["status"]
        if record == before and status == current["status"]:
            return current
        conn.execute(
            f"UPDATE memories SET {', '.join(f'{field} = ?' for field in FIELDS)}, "
            "updated_at = ?, status = ?, version = version + 1 WHERE id = ?",
            (*encode(record), timestamp(), status, memory_id),
        )
        saved = get(conn, memory_id)
        snapshot(conn, saved)
    return saved


def delete(conn, memory_id, expected_version):
    with transaction(conn):
        check_version(get(conn, memory_id), expected_version)
        conn.execute("DELETE FROM memories WHERE id = ?", (memory_id,))


def bounds(limit, offset):
    if type(limit) is not int or not 1 <= limit <= 50:
        raise MemoryError("limit must be between 1 and 50")
    if type(offset) is not int or not 0 <= offset <= 10000:
        raise MemoryError("offset must be between 0 and 10000")


def search(conn, query=None, *, namespace=None, project=None, kind=None, tag=None,
           verification=None, updated_since=None, status="active", limit=10, offset=0):
    bounds(limit, offset)
    where = ["m.status = ?"]
    params = [choice(status, "status", STATUSES)]
    join = ""
    order = "m.updated_at DESC, m.id"
    if query is not None:
        terms = re.findall(r"[^\W_]+", text(query, "query", 240), flags=re.UNICODE)
        if not 1 <= len(terms) <= 16:
            raise MemoryError("Search needs 1–16 words")
        join = "JOIN memory_fts ON memory_fts.rowid = m.rowid"
        where.append("memory_fts MATCH ?")
        params.append(" AND ".join(f'"{term}"' for term in terms))
        order = f"bm25(memory_fts, 6, 1, 2, 2), {order}"
    filters = {
        "namespace": text(namespace, "namespace", 64) if namespace is not None else None,
        "project": text(project, "project", 120, empty=True) if project is not None else None,
        "kind": choice(kind, "kind", KINDS) if kind is not None else None,
        "verification": choice(verification, "verification", VERIFICATION)
        if verification is not None else None,
    }
    for field, value in filters.items():
        if value is not None:
            where.append(f"m.{field} = ?")
            params.append(value)
    if tag is not None:
        where.append("EXISTS (SELECT 1 FROM json_each(m.tags) WHERE value = ?)")
        params.append(text(tag, "tag", 64).casefold())
    if updated_since is not None:
        where.append("m.updated_at >= ?")
        params.append(iso_date(updated_since, "updated_since"))
    rows = conn.execute(
        "SELECT m.id, m.version, m.title, substr(m.content, 1, 280) AS excerpt, m.tags, "
        "m.namespace, m.project, m.kind, m.provenance, m.verification, m.updated_at, "
        f"m.review_on, m.status FROM memories m {join} WHERE {' AND '.join(where)} "
        f"ORDER BY {order} LIMIT ? OFFSET ?", (*params, limit, offset),
    )
    return [decoded(row) for row in rows]


def history(conn, memory_id, limit=5, before_version=None):
    if type(limit) is not int or not 1 <= limit <= 10:
        raise MemoryError("history limit must be between 1 and 10")
    if before_version is not None and (type(before_version) is not int or before_version < 1):
        raise MemoryError("before_version must be a positive integer")
    current = get(conn, memory_id)
    rows = conn.execute(
        "SELECT snapshot FROM revisions WHERE memory_id = ? AND version < ? "
        "ORDER BY version DESC LIMIT ?",
        (memory_id, before_version if before_version is not None else current["version"] + 1, limit),
    )
    return [json.loads(row[0]) for row in rows]


def health(conn):
    integrity = [row[0] for row in conn.execute("PRAGMA integrity_check")]
    if integrity != ["ok"] or conn.execute("PRAGMA foreign_key_check").fetchone():
        raise MemoryError("Database integrity check failed")
    with transaction(conn):
        conn.execute("INSERT INTO memory_fts(memory_fts, rank) VALUES ('integrity-check', 1)")
    return {"schema": SCHEMA_VERSION, "integrity": "ok",
            "records": conn.execute("SELECT count(*) FROM memories").fetchone()[0]}


def checkpoint(conn):
    busy, _, _ = conn.execute("PRAGMA wal_checkpoint(TRUNCATE)").fetchone()
    return busy == 0


def export(conn, destination):
    with new_output(destination) as path, path.open("w", encoding="utf-8") as file:
        # Keep a consistent read snapshot while streaming the records and their history.
        conn.execute("BEGIN")
        try:
            file.write('{"format":"amber-memory","version":1,"records":[\n')
            for index, row in enumerate(conn.execute("SELECT * FROM memories ORDER BY id")):
                record = decoded(row)
                if index:
                    file.write(",\n")
                file.write('{"record":')
                json.dump(record, file, ensure_ascii=False)
                file.write(',"history":[')
                for revision_index, revision in enumerate(conn.execute(
                    "SELECT snapshot FROM revisions WHERE memory_id = ? ORDER BY version",
                    (record["id"],),
                )):
                    if revision_index:
                        file.write(",")
                    file.write(revision[0])
                file.write("]}")
            file.write("\n]}\n")
        finally:
            conn.rollback()


def backup(conn, destination):
    with new_output(destination) as path:
        target = sqlite3.connect(path.as_uri() + "?mode=rw", uri=True, timeout=5)
        deadline = monotonic() + 10

        def progress(status, _remaining, _total):
            if status in (sqlite3.SQLITE_BUSY, sqlite3.SQLITE_LOCKED) and monotonic() >= deadline:
                raise MemoryError("Database remained busy during backup; retry later")

        try:
            conn.backup(target, pages=128, progress=progress, sleep=0.1)
            target.execute("PRAGMA journal_mode = DELETE")
            if target.execute("PRAGMA quick_check").fetchone()[0] != "ok":
                raise MemoryError("Backup integrity check failed")
        finally:
            target.close()


def restore(source, destination):
    source = private_path(source)
    check_file(source)
    conn = sqlite3.connect(source.as_uri() + "?mode=ro", uri=True, timeout=5)
    try:
        version = conn.execute("PRAGMA user_version").fetchone()[0]
        if (conn.execute("PRAGMA application_id").fetchone()[0] != APP_ID
                or not 1 <= version <= SCHEMA_VERSION
                or conn.execute("PRAGMA quick_check").fetchone()[0] != "ok"):
            raise MemoryError("Invalid or incompatible Amber Memory backup")
        dest = private_path(destination, create_parent=True)
        if any(os.path.lexists(f"{dest}{suffix}") for suffix in ("-wal", "-shm", "-journal")):
            raise MemoryError("Restore requires a fresh destination with no SQLite sidecars")
        backup(conn, dest)
    finally:
        conn.close()
