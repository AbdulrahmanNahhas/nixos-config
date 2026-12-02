"""Exercise OpenCode's real instruction and permission paths without a cloud model."""

import argparse
import base64
import http.server
import json
import os
import queue
import re
import subprocess
import tempfile
import threading
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ADAPTER = ROOT / "home/apps/opencode"
RECORD = {"record": {
    "kind": "fact", "title": "Synthetic smoke record", "content": "Fixture",
    "provenance": "observation",
}}
PASSWORD = "amber-isolated-test"


def eventually(check):
    deadline = time.monotonic() + 15
    while time.monotonic() < deadline:
        result = check()
        if result:
            return result
        time.sleep(0.1)
    raise RuntimeError(f"Timed out: {check.__name__}")


class FixtureModel(http.server.BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        messages = json.dumps(body.get("messages", []))
        labels = re.findall(
            r"AMBER_(?:DENY|BLOCK_[A-Z]+|REJECT|APPROVE|PLAN|SANDBOX|READ_[A-Z]+|LIB(?:READ|WRITE|COMMAND)_[A-Z]+)",
            messages,
        )
        label = labels[-1] if labels else None
        tools = {item["function"]["name"] for item in body.get("tools", [])}
        delta, finish = {"role": "assistant", "content": "Fixture done."}, "stop"

        if label and tools and label not in self.server.seen:
            self.server.seen.add(label)
            self.server.requests.put((label, tools, messages))
            if label != "AMBER_DENY" and label != "AMBER_PLAN":
                if label == "AMBER_SANDBOX":
                    method, arguments = "sandbox_run", {
                        "files": {"sample.json": '{"value": 42}'},
                        "script": (
                            "set -eu; test ! -e /run; test ! -e /home; test ! -e /saved; "
                            "test -z \"${OPENCODE_SERVER_PASSWORD+x}\"; "
                            "test \"$(ls /sys/class/net 2>/dev/null || true)\" = ''; "
                            "test \"$(sed -n '3,$s/^ *\\([^:]*\\):.*/\\1/p' /proc/net/dev)\" = lo; "
                            "test \"$(jq .value /inputs/sample.json)\" = 42; "
                            "if (echo changed > /inputs/sample.json) 2>/dev/null; then exit 1; fi; "
                            "if (echo changed > /dev/fixture) 2>/dev/null; then exit 1; fi; "
                            "echo isolated-ok > /tmp/result; cat /tmp/result"
                        ),
                    }
                elif label.startswith("AMBER_READ_"):
                    method, arguments = "search", {"query": "Synthetic smoke record"}
                elif label.startswith("AMBER_LIBREAD_"):
                    method, arguments = "library_read", {"path": "fixture.md"}
                elif label.startswith(("AMBER_LIBWRITE_", "AMBER_LIBCOMMAND_")):
                    method, arguments = "library_write", {
                        "path": "radar/tried.md", "content": "Synthetic trial", "expected_sha256": None,
                    }
                elif label.startswith("AMBER_BLOCK_"):
                    method, arguments = "library_write", {
                        "path": "forbidden.md", "content": "Must not be written", "expected_sha256": None,
                    }
                else:
                    method, arguments = "create", RECORD
                name = f"amber_{method}"
                if not self.server.native_mcp:
                    code = f"return await tools.amber.{method}(" + json.dumps(arguments) + ");"
                    name, arguments = "execute", {"code": code}
                if name in tools:
                    delta = {"role": "assistant", "tool_calls": [{
                        "index": 0, "id": "call_fixture", "type": "function",
                        "function": {"name": name, "arguments": json.dumps(arguments)},
                    }]}
                    finish = "tool_calls"
        elif label and label not in self.server.completed_reads:
            results = [message.get("content") for message in body.get("messages", [])
                       if message.get("role") == "tool"]
            if results:
                self.server.completed_reads[label] = results

        chunk = {"id": "fixture", "object": "chat.completion.chunk", "created": 1, "model": "smoke"}
        choices = [
            {"index": 0, "delta": delta, "finish_reason": None},
            {"index": 0, "delta": {}, "finish_reason": finish},
        ]
        response = "".join(
            "data: " + json.dumps(chunk | {"choices": [choice]}) + "\n\n"
            for choice in choices
        ).encode() + b"data: [DONE]\n\n"
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Content-Length", str(len(response)))
        self.end_headers()
        self.wfile.write(response)


def configure(root, project, options, port):
    home = root / "home"
    config_path = home / ".config/opencode"
    config_path.mkdir(parents=True)
    (config_path / "AGENTS.md").symlink_to(ROOT / "ai/AGENTS.md")
    for group in ("agents", "commands"):
        (config_path / group).mkdir()
        for path in (ADAPTER / group).glob("*.md"):
            (config_path / group / path.name).symlink_to(path)
    for path in (ROOT / "ai/skills").glob("*/SKILL.md"):
        link = home / ".agents/skills" / path.parent.name / path.name
        link.parent.mkdir(parents=True)
        link.symlink_to(path)
    project.mkdir()
    subprocess.run(["git", "init", "-q"], cwd=project, check=True)

    database = root / "data/amber-atelier/memory.sqlite3"
    library = root / "library"
    library.mkdir(mode=0o700)
    (library / "fixture.md").write_text("Synthetic library file")
    settings = json.loads(options.settings.read_text(encoding="utf-8"))
    if "--allow-writes" not in settings["mcp"]["servers"]["amber"]["command"]:
        raise ValueError("This smoke test expects the write-enabled Shadow configuration")
    config = {
        "default_agent": settings["default_agent"],
        "permissions": settings["permissions"],
        "agents": settings["agents"] | {"plan": settings["agents"]["plan"] | {"model": "fixture/smoke"}},
        "instructions": [str(ROOT / "ai/SOUL.md")],
        "update": "disable",
        "share": "disabled",
        "mcp": {"servers": {"amber": {
            "type": "local",
            "codemode": not options.native_mcp,
            "command": [
                str(options.package / "bin/amber-memory-mcp"),
                "--database", str(database), "--allow-writes", "--library-root", str(library),
                "--enable-sandbox",
            ],
        }}},
    }
    config["providers"] = {"fixture": {
        "name": "Local synthetic fixture",
        "package": "@opencode/ai/providers/openai-compatible",
        "settings": {"baseURL": f"http://127.0.0.1:{port}/v1", "apiKey": "fixture"},
        "models": {"smoke": {"name": "Fixture", "capabilities": {"tool": True}}},
    }}
    config["model"] = "fixture/smoke"
    (config_path / "opencode.json").write_text(json.dumps(config), encoding="utf-8")
    isolated_env = {
        "PATH": os.environ["PATH"], "HOME": str(home), "OPENCODE_TEST_HOME": str(home),
        "OPENCODE_DISABLE_MODELS_FETCH": "true", "OPENCODE_SERVER_PASSWORD": PASSWORD,
        "XDG_CONFIG_HOME": str(home / ".config"), "XDG_DATA_HOME": str(root / "data"),
        "XDG_STATE_HOME": str(root / "state"), "XDG_CACHE_HOME": str(root / "cache"),
    }
    return database, library, isolated_env, settings["agents"]


def verify(url, project, model, operator, configured_agents, library):
    auth = base64.b64encode(f"opencode:{PASSWORD}".encode()).decode()

    def api(path, body=None):
        data = None if body is None else json.dumps(body).encode()
        request = urllib.request.Request(url + path, data, {
            "Authorization": "Basic " + auth,
            "Content-Type": "application/json",
            "x-opencode-directory": str(project),
        })
        with urllib.request.urlopen(request, timeout=10) as response:
            return json.loads(response.read() or "{}")

    def entries(path):
        return api(path).get("data", [])

    def assert_inventory(endpoint, key, expected):
        def discovered():
            return expected <= {entry[key] for entry in entries(endpoint)}
        eventually(discovered)

    expected_agents = {p.stem for p in (ADAPTER / "agents").glob("*.md")}
    assert set(configured_agents) == expected_agents | {"build", "plan"}
    assert_inventory("/api/agent", "id", expected_agents)
    agents = {entry["id"]: entry for entry in entries("/api/agent")}
    assert {agent["id"] for agent in agents.values()
            if not agent["hidden"] and agent["mode"] != "subagent"} == expected_agents
    assert agents["build"]["hidden"] and agents["plan"]["hidden"]
    assert {"compaction", "title", "summary"} <= set(agents)
    for agent_id in expected_agents:
        settings = configured_agents[agent_id]
        provider, model_ref = settings["model"].split("/", 1)
        model_id, _, variant = model_ref.partition("#")
        actual = agents[agent_id]["model"]
        assert (actual["providerID"], actual["id"], actual.get("variant", "")) == (
            provider, model_id, variant,
        ), actual
    print("Six selectable siblings with model preferences; Build and Plan hidden.")
    pearl_rules = agents["pearl"]["permissions"]
    assert not any(rule["action"] == "read" and rule["resource"] == "*"
                   and rule["effect"] == "deny" for rule in pearl_rules)
    for action in ("edit", "shell", "glob", "grep"):
        assert {"action": action, "resource": "*", "effect": "deny"} in pearl_rules
    assert_inventory("/api/command", "name", {p.stem for p in (ADAPTER / "commands").glob("*.md")})
    assert_inventory("/api/skill", "id", {p.parent.name for p in (ROOT / "ai/skills").glob("*/SKILL.md")})
    api("/api/experimental/mcp/amber/connect", {})
    eventually(lambda: any(entry["name"] == "amber" and entry["status"]["status"] == "connected"
                           for entry in entries("/api/mcp")))
    print("Agent, command and skill discovery and packaged MCP connection passed.")

    def begin(label, agent=None, command=None):
        # Set the session model explicitly; no turn can use the configured cloud preference.
        session_options = {"model": {"providerID": "fixture", "id": "smoke"}}
        if agent:
            session_options["agent"] = agent
        response = api("/api/session", session_options)
        session = response.get("data", response)
        session_id = session["id"]
        if command:
            api(f"/api/session/{session_id}/command", {"name": command, "text": label})
        else:
            api(f"/api/session/{session_id}/prompt", {"text": label})
        seen_label, tools, messages = model.requests.get(timeout=15)
        assert seen_label == label, seen_label
        assert "Shared Agent Instructions" in messages
        assert "One origin. Six minds. Infinite curiosity." in messages
        return session_id, tools, messages

    _, tools, messages = begin("AMBER_DENY", "opal")
    assert "You are Opal" in messages
    if model.native_mcp:
        assert {"amber_search", "amber_library_read"} <= tools
        assert not {"amber_create", "amber_library_write"} & tools
        print("Opal has read tools but no write tool in native MCP routing.")

    for agent_id in ("opal", "obsidian", "quartz"):
        label = f"AMBER_BLOCK_{agent_id.upper()}"
        session_id, tools, _ = begin(label, agent_id)
        if model.native_mcp:
            assert not {"amber_create", "amber_update", "amber_archive", "amber_library_write"} & tools
        else:
            result = eventually(lambda: model.completed_reads.get(label))
            denied = ("denied", "Unknown tool 'amber.library_write'")
            assert any(marker.casefold() in json.dumps(result).casefold() for marker in denied), result
        assert not entries(f"/api/session/{session_id}/permission")
        assert not (library / "forbidden.md").exists()
    print("All three read-only siblings are blocked from library writes.")

    def verify_search(label, agent_id, command=None):
        session_id, tools, _ = begin(label, agent_id, command)
        assert ("amber_search" if model.native_mcp else "execute") in tools
        path = f"/api/session/{session_id}/permission"

        def search_completed_without_prompt():
            assert not entries(path), f"{agent_id}: Amber search prompted for approval"
            return model.completed_reads.get(label)

        results = eventually(search_completed_without_prompt)
        assert "[]" in json.dumps(results), (agent_id, results)
        return session_id

    for agent_id in sorted(expected_agents):
        verify_search(f"AMBER_READ_{agent_id.upper()}", agent_id)
        label = f"AMBER_LIBREAD_{agent_id.upper()}"
        session_id, _, _ = begin(label, agent_id)
        results = eventually(lambda: model.completed_reads.get(label))
        assert not entries(f"/api/session/{session_id}/permission")
        assert "Synthetic library file" in json.dumps(results), (agent_id, results)
    print("All six siblings completed Amber search without a permission prompt.")
    print("All six siblings read the shared library without a permission prompt.")

    session_id, _, _ = begin("AMBER_SANDBOX", "pearl")
    sandbox_result = eventually(lambda: model.completed_reads.get("AMBER_SANDBOX"))
    assert not entries(f"/api/session/{session_id}/permission")
    assert "isolated-ok" in json.dumps(sandbox_result), sandbox_result
    print("Pearl ran prompt-free offline checks inside Bubblewrap.")

    session_id = verify_search("AMBER_READ_COMMAND", "opal", "recall")
    current = api(f"/api/session/{session_id}")
    assert current.get("data", current)["agent"] == "opal"
    print("/recall kept Opal and the existing synthetic session model.")

    session_id, tools, messages = begin("AMBER_PLAN", command="plan")
    assert "in read-only planning mode" in messages
    current = api(f"/api/session/{session_id}")
    assert current.get("data", current)["agent"] == "plan"
    for action in ("edit", "shell", "amber_create", "amber_update", "amber_archive", "amber_library_write"):
        assert any(rule == {"action": action, "resource": "*", "effect": "deny"}
                   for rule in agents["plan"]["permissions"]), action
    assert not tools.intersection({"edit", "patch", "write", "shell", "subagent", "amber_create"})
    print("/plan routes to read-only Ruby planning mode in the same session.")

    target = library / "radar/tried.md"
    for label, command, decision in (("AMBER_LIBWRITE_REJECT", None, "reject"),
                                     ("AMBER_LIBCOMMAND_APPROVE", "remember", "once")):
        session_id, _, _ = begin(label, "pearl", command)
        current = api(f"/api/session/{session_id}")
        assert current.get("data", current)["agent"] == "pearl"
        path = f"/api/session/{session_id}/permission"
        request = eventually(lambda: next(iter(entries(path)), None))
        assert request.get("permission", request.get("action")) == "amber_library_write", request
        assert not target.exists()
        api(f"{path}/{request['id']}/reply", {"decision": decision})
        eventually(lambda: not entries(path))
        if decision == "reject":
            assert not target.exists()
        else:
            eventually(lambda: target.is_file())
            assert target.read_text() == "Synthetic trial"
    print("Pearl library writes respect reject/approve; /remember stayed in session.")

    def records():
        return json.loads(subprocess.check_output(operator, timeout=10))["records"]

    for label, decision, count in (("AMBER_REJECT", "reject", 0), ("AMBER_APPROVE", "once", 1)):
        session_id, tools, messages = begin(label)
        assert "You are Ruby" in messages, "Ruby was not the default"
        assert ("amber_create" if model.native_mcp else "execute") in tools
        path = f"/api/session/{session_id}/permission"
        request = eventually(lambda: next(iter(entries(path)), None))
        assert request.get("permission", request.get("action")) == "amber_create", request
        assert records() == 0, "The tool wrote before approval"
        api(f"{path}/{request['id']}/reply", {"decision": decision})
        eventually(lambda: not entries(path))
        if count:
            eventually(lambda: records() == count)
        assert records() == count
        print(f"MCP create with decision={decision} left {count} records.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--settings", type=Path, required=True, help="Evaluated Shadow OpenCode settings JSON")
    parser.add_argument("--package", type=Path, required=True, help="Built Amber Memory package path")
    parser.add_argument("--native-mcp", action="store_true", help="Test native tools instead of Code Mode")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="amber-smoke-") as directory, http.server.ThreadingHTTPServer(
        ("127.0.0.1", 0), FixtureModel
    ) as model:
        model.requests, model.seen, model.native_mcp = queue.Queue(), set(), args.native_mcp
        model.completed_reads = {}
        threading.Thread(target=model.serve_forever, daemon=True).start()
        root = Path(directory)
        project = root / "project"
        database, library, env, configured_agents = configure(root, project, args, model.server_port)
        operator = [str(args.package / "bin/amber-memory"), "--database", str(database), "health"]
        log = root / "server.log"
        with log.open("w", encoding="utf-8") as output, subprocess.Popen(
            ["opencode", "serve", "--hostname", "127.0.0.1", "--port", "0"],
            cwd=project, env=env, stdout=output, stderr=subprocess.STDOUT,
        ) as process:
            try:
                def listening():
                    server_log = log.read_text(encoding="utf-8")
                    if process.poll() is not None:
                        raise RuntimeError(f"Fixture server exited: {server_log}")
                    return re.search(r"server listening on (http://127\.0\.0\.1:[0-9]+)", server_log)

                url = eventually(listening).group(1)
                verify(url, project, model, operator, configured_agents, library)
            finally:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
                model.shutdown()


if __name__ == "__main__":
    main()
