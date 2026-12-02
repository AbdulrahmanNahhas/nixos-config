import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import database as db


class MCPTests(unittest.TestCase):
    def exercise(self, writable):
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
                    self.assertEqual(expected, set(tools))
                    self.assertTrue(tools["search"]["annotations"]["readOnlyHint"])
                    self.assertIn("query", tools["search"]["inputSchema"]["required"])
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
                finally:
                    process.terminate()
                    process.wait(timeout=5)

    def test_read_only_surface(self):
        self.exercise(False)

    def test_write_surface_and_schema(self):
        self.exercise(True)
