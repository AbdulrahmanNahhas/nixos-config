"""Inspect portable skill structure, local links and OpenCode definitions."""

import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

import yaml

ROOT = Path(__file__).resolve().parents[2]
SKILLS = ROOT / "ai/skills"
OPENCODE = ROOT / "home/apps/opencode"
AGENTS = {
    "ruby": "#E65E79", "onyx": "#83848F", "quartz": "#A3C9D8",
    "obsidian": "#7971A3", "opal": "#CE95D6", "pearl": "#87B8ED",
}
COMMANDS = {
    "commit", "remember", "recall", "learn", "update", "review", "validate",
    "skill-review", "memory-review", "forget", "handoff", "improve",
    "quick", "plan", "build", "research", "architect", "team",
}
MEMORY_WRITES = {"amber_create", "amber_update", "amber_archive", "amber_library_write"}
LINK = re.compile(r"(?<!!)\[[^\]\n]+\]\(([^\s()]+)\)")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def parse(path):
    text = path.read_text(encoding="utf-8")
    fields = text.split("\n---\n", 1)
    require(text.startswith("---\n") and len(fields) == 2, "missing frontmatter")
    config = yaml.safe_load(fields[0][4:])
    require(isinstance(config, dict), "expected mapping frontmatter")
    description = config.get("description")
    require(isinstance(description, str) and 0 < len(description) <= 1024, "invalid description")
    require(fields[1].strip(), "missing instruction body")
    return config, fields[1]


def links(path, text):
    # Fenced examples may document hypothetical filenames.
    prose = re.sub(r"^\x60{3,}[^\n]*\n.*?^\x60{3,}[^\n]*$", "", text, flags=re.MULTILINE | re.DOTALL)
    for link in LINK.findall(prose):
        reference = urlsplit(link)
        if reference.scheme or not reference.path or reference.path.startswith("/"):
            continue
        target = (path.parent / unquote(reference.path)).resolve()
        require(target.is_relative_to(ROOT) and target.exists(), f"broken local link: {link}")


def check_skill(path):
    config, body = parse(path)
    name = config.get("name")
    require(name == path.parent.name and len(name) <= 64
            and re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", name), "invalid or mismatched skill name")
    require(len(body.splitlines()) <= 500, "move detail into references")


def check_agent(path):
    config, _ = parse(path)
    expected_mode = "primary" if path.stem == "ruby" else "all"
    require(config.get("mode") == expected_mode and config.get("color") == AGENTS[path.stem],
            "incorrect agent mode or color")
    for rule in config.get("permissions", []):
        require(set(rule) == {"action", "resource", "effect"}
                and rule["effect"] in ("ask", "allow", "deny"), "invalid V2 permission rule")
        require(path.stem == "ruby" or rule["action"] != "subagent", "a sibling grants delegation")
        if rule["action"] == "skill" and rule["effect"] == "allow":
            require((SKILLS / rule["resource"] / "SKILL.md").is_file(), "unknown skill in allowlist")
    if path.stem == "ruby":
        destinations = {
            rule["resource"] for rule in config["permissions"]
            if rule["action"] == "subagent" and rule["effect"] == "allow"
        }
        require(destinations == set(AGENTS) - {"ruby"}, "unexpected delegation graph")
    if path.stem in {"opal", "obsidian", "quartz"}:
        denied = {rule["action"] for rule in config["permissions"]
                  if rule["resource"] == "*" and rule["effect"] == "deny"}
        require(MEMORY_WRITES <= denied, "read-only sibling must deny every Amber write")


def check_command(path):
    config, body = parse(path)
    require("$ARGUMENTS" in body, "missing argument placeholder")
    if path.stem == "plan":
        require(config.get("agent") == "plan" and config.get("subagent") is False,
                "planning must use the read-only profile in the current session")
    elif path.stem in {"recall", "remember"}:
        require(set(config) == {"description"}, "memory command must inherit the current agent and model")
    else:
        require(config.get("agent", "ruby") in AGENTS, "unknown command agent")
    require(set(config) <= {"description", "agent", "model", "subagent"}, "unexpected command field")


def main():
    checks = [
        (sorted(SKILLS.glob("*/SKILL.md")), check_skill),
        (sorted((OPENCODE / "agents").glob("*.md")), check_agent),
        (sorted((OPENCODE / "commands").glob("*.md")), check_command),
        (sorted(SKILLS.glob("**/*.md")), lambda path: links(path, path.read_text(encoding="utf-8"))),
    ]
    errors = []
    for paths, check in checks:
        for path in paths:
            try:
                check(path)
            except (ValueError, KeyError, TypeError, yaml.YAMLError) as exc:
                errors.append(f"{path.relative_to(ROOT)}: {exc}")
    if {path.stem for path in checks[1][0]} != set(AGENTS):
        errors.append("Unexpected agent inventory")
    if {path.stem for path in checks[2][0]} != COMMANDS:
        errors.append("Unexpected command inventory")
    if (ROOT / ".agents/skills").resolve() != SKILLS:
        errors.append("Broken shared skill discovery path")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print(f"Checked {len(checks[0][0])} skills, {len(AGENTS)} agents, {len(COMMANDS)} commands and local skill links.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
