CREATE TABLE memories (
    id TEXT PRIMARY KEY NOT NULL,
    namespace TEXT NOT NULL,
    project TEXT NOT NULL,
    kind TEXT NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    tags TEXT NOT NULL CHECK (json_valid(tags)),
    sources TEXT NOT NULL CHECK (json_valid(sources)),
    provenance TEXT NOT NULL,
    verification TEXT NOT NULL CHECK (verification IN ('unverified', 'verified', 'disputed')),
    confidence REAL CHECK (confidence BETWEEN 0 AND 1),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    verified_at TEXT,
    review_on TEXT,
    status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
    version INTEGER NOT NULL CHECK (version >= 1)
);
CREATE INDEX memories_recency ON memories(status, updated_at DESC, id);
CREATE INDEX memories_scope ON memories(namespace, project, kind);
CREATE TABLE revisions (
    memory_id TEXT NOT NULL REFERENCES memories(id) ON DELETE CASCADE,
    version INTEGER NOT NULL,
    snapshot TEXT NOT NULL CHECK (json_valid(snapshot)),
    PRIMARY KEY (memory_id, version)
);
CREATE VIRTUAL TABLE memory_fts USING fts5(
    title, content, tags, project, content='memories', content_rowid='rowid',
    tokenize='unicode61'
);
CREATE TRIGGER memory_insert AFTER INSERT ON memories BEGIN
    INSERT INTO memory_fts(rowid, title, content, tags, project)
    VALUES (new.rowid, new.title, new.content, new.tags, new.project);
END;
CREATE TRIGGER memory_delete AFTER DELETE ON memories BEGIN
    INSERT INTO memory_fts(memory_fts, rowid, title, content, tags, project)
    VALUES ('delete', old.rowid, old.title, old.content, old.tags, old.project);
END;
CREATE TRIGGER memory_update AFTER UPDATE OF title, content, tags, project ON memories BEGIN
    INSERT INTO memory_fts(memory_fts, rowid, title, content, tags, project)
    VALUES ('delete', old.rowid, old.title, old.content, old.tags, old.project);
    INSERT INTO memory_fts(rowid, title, content, tags, project)
    VALUES (new.rowid, new.title, new.content, new.tags, new.project);
END;

INSERT INTO memory_fts(memory_fts, rank) VALUES ('secure-delete', 1);
