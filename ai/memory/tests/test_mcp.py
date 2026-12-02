import fcntl
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import database as db


class MCPTests(unittest.TestCase):
    def exercise(self, writable, library=False):
        with tempfile.TemporaryDirectory() as root:
            path = Path(root) / "memory.sqlite3"
            server = Path(db.__file__).with_name("server.py")
            messages = [
                {"id": 1, "method": "initialize", "params": {
                    "protocolVersion": "2025-11-25", "capabilities": {},
                    "clientInfo": {"name": "amber-test", "version": "1"},
                }},
                {"method": "notifications/initialized"},
                {"id": 2, "method": "tools/list"},
            ]
            command = [sys.executable, str(server), "--database", str(path)]
            if writable:
                command.append("--allow-writes")
            if library:
                command.extend(("--library-root", root))
            # Send one request at a time; the transport may execute requests concurrently.
            with subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.PIPE, text=True) as process:
                def send(message):
                    process.stdin.write(json.dumps({"jsonrpc": "2.0"} | message) + "\n")
                    process.stdin.flush()
                    if "id" not in message:
                        return None
                    line = process.stdout.readline()
                    self.assertTrue(line, process.stderr.read() if not line else "")
                    response = json.loads(line)
                    self.assertEqual(message["id"], response["id"])
                    return response

                try:
                    self.assertIn("result", send(messages[0]))
                    send(messages[1])
                    tools = {tool["name"]: tool for tool in send(messages[2])["result"]["tools"]}
                    expected = {"search", "list_records", "get", "history"}
                    if writable:
                        expected |= {"create", "update", "archive"}
                    if library:
                        expected |= {"library_list", "library_read"}
                        if writable:
                            expected.add("library_write")
                    self.assertEqual(expected, set(tools))
                    self.assertTrue(tools["search"]["annotations"]["readOnlyHint"])
                    self.assertIn("query", tools["search"]["inputSchema"]["required"])
                    if library and writable:
                        self.assertTrue(tools["library_write"]["annotations"]["destructiveHint"])
                        self.assertIn("expected_sha256", tools["library_write"]["inputSchema"]["required"])
                    if writable:
                        record = {"kind": "fact", "title": "Portable", "content": "SQLite",
                                  "provenance": "observation"}
                        response = send({"id": 3, "method": "tools/call", "params": {
                            "name": "create", "arguments": {"record": record},
                        }})
                        self.assertFalse(response["result"].get("isError"), response)
                        with db.connect(path) as conn:
                            self.assertEqual(1, db.health(conn)["records"])
                        response = send({"id": 4, "method": "tools/call", "params": {
                            "name": "create", "arguments": {"record": record | {"private": True}},
                        }})
                        self.assertTrue("error" in response or response["result"].get("isError"))
                    if library:
                        self.check_library(Path(root), send, writable)
                finally:
                    process.terminate()
                    process.wait(timeout=5)

    def test_read_only_surface(self):
        self.exercise(False)

    def test_write_surface_and_schema(self):
        self.exercise(True)

    def test_library_read_only(self):
        self.exercise(False, library=True)

    def test_library_write(self):
        self.exercise(True, library=True)

    def check_library(self, root, send, writable):
        counter = iter(range(10, 100))

        def call(name, *, fails=False, **arguments):
            response = send({"id": next(counter), "method": "tools/call",
                             "params": {"name": name, "arguments": arguments}})
            result = response.get("result", {})
            self.assertEqual(fails, bool("error" in response or result.get("isError")), response)
            if not fails:
                if "structuredContent" in result:
                    return result["structuredContent"]
                return json.loads(result["content"][0]["text"])

        (root / "fixture.yaml").write_text("status: playing\n")
        (root / "credentials.json").write_text("{}")
        (root / "database-copy.sqlite3").write_text("not data")
        (root / "link.md").symlink_to(root / "credentials.json")
        (root / "escape").symlink_to(root.parent, target_is_directory=True)
        os.link(root / "credentials.json", root / "hardlink.txt")
        os.mkfifo(root / "pipe.txt")
        (root / "executable.txt").touch(mode=0o700)
        (root / "oversize.txt").write_bytes(b"x" * (1024 * 1024 + 1))
        invalid_name = os.open(os.fsencode(root) + b"/bad-\xff.txt", os.O_CREAT | os.O_WRONLY, 0o600)
        os.close(invalid_name)
        entries = call("library_list")["entries"]
        self.assertEqual(["fixture.yaml"], [entry["name"] for entry in entries])
        first = call("library_read", path="fixture.yaml")
        self.assertEqual("status: playing\n", first["content"])
        for path in ("../fixture.yaml", str(root / "fixture.yaml"), "link.md", "hardlink.txt",
                     "credentials.json", "memory.sqlite3", "escape/test.txt", "pipe.txt",
                     "executable.txt", "oversize.txt"):
            call("library_read", path=path, fails=True)
        call("library_list", offset=10_001, fails=True)
        (root / "another.md").touch()
        page = call("library_list", limit=1)
        self.assertEqual(["another.md"], [entry["name"] for entry in page["entries"]])
        self.assertEqual(1, page["next_offset"])
        page = call("library_list", limit=1, offset=page["next_offset"])
        self.assertEqual(["fixture.yaml"], [entry["name"] for entry in page["entries"]])
        self.assertIsNone(page["next_offset"])
        if not writable:
            return

        directory = os.open(root, os.O_RDONLY | os.O_DIRECTORY)
        try:
            fcntl.flock(directory, fcntl.LOCK_EX | fcntl.LOCK_NB)
            call("library_read", path="fixture.yaml", fails=True)
            call("library_write", path="fixture.yaml", content="status: busy\n",
                 expected_sha256=first["sha256"], fails=True)
        finally:
            os.close(directory)
        call("library_write", path="fixture.yaml", content="status: [", expected_sha256=first["sha256"],
             fails=True)
        self.assertEqual(first, call("library_read", path="fixture.yaml"))
        same = call("library_write", path="fixture.yaml", content=first["content"],
                    expected_sha256=first["sha256"])
        self.assertFalse(same["changed"])
        self.assertEqual(first["sha256"], same["sha256"])
        changed = call("library_write", path="fixture.yaml", content="status: completed\n",
                       expected_sha256=first["sha256"])
        self.assertTrue(changed["changed"])
        call("library_write", path="fixture.yaml", content="status: stale\n",
             expected_sha256=first["sha256"], fails=True)
        call("library_write", path="fixture.yaml", content="status: copied\n",
             expected_sha256=None, fails=True)
        for path in ("escape/test.txt", "link.md", "hardlink.txt", "secrets/new.md", "code.py"):
            call("library_write", path=path, content="unsafe", expected_sha256=None, fails=True)
        for invalid in ('{"x": 1, "x": 2}', '{"x": NaN}'):
            call("library_write", path="radar/tried.json", content=invalid, expected_sha256=None, fails=True)
        self.assertFalse((root / "radar").exists())
        call("library_write", path="radar/tried.json", content='{"tried": []}', expected_sha256=None)
        call("library_write", path="radar/events.jsonl", content='{"name":"a\u2028b"}\n{"name":"c"}\n',
             expected_sha256=None)
        self.assertEqual('{"tried": []}', (root / "radar/tried.json").read_text())
        self.assertEqual(0o600, (root / "radar/tried.json").stat().st_mode & 0o777)
        self.assertEqual("status: completed\n", (root / "fixture.yaml").read_text())
