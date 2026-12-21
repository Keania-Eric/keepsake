#!/usr/bin/env python3
"""Offline checks for the Keepsake OpenAPI spec. Run from the repo root:
python3 -I openapi/check.py

1. Every $ref resolves (across files).
2. Every operation has operationId, x-repository, tags and responses.
3. x-repository names a real method (or a list of them) on a Dart interface
   in mobile/lib/data/repositories/.
4. Every example validates against its schema (JSON Schema 2020-12): media
   `example`/`examples` and schema-level `example`/`examples`.
5. operationIds are unique.

With --responses DIR (recorded by the backend's contract tests, see
openapi/README.md), it also checks real responses: each status is documented,
each body validates against its schema, and every documented status of a
recorded operation was produced.
"""

import json
import re
import sys
from pathlib import Path

import jsonschema
import yaml

ROOT = Path(__file__).resolve().parent
REPOS = ROOT.parent / "mobile/lib/data/repositories"
METHODS = ("get", "put", "post", "patch", "delete")
errors: list[str] = []
_files: dict[Path, dict] = {}


def load(path: Path) -> dict:
    if path not in _files:
        try:
            _files[path] = yaml.safe_load(path.read_text()) or {}
        except yaml.YAMLError as e:
            sys.exit(f"{path.relative_to(ROOT)}: not valid YAML\n{e}")
    return _files[path]


def resolve(ref: str, base: Path) -> tuple[object, Path]:
    file, _, pointer = ref.partition("#")
    path = (base.parent / file).resolve() if file else base
    if not path.exists():
        raise KeyError(f"missing file {file}")
    node = load(path)
    for part in filter(None, pointer.split("/")):
        node = node[part.replace("~1", "/").replace("~0", "~")]
    return node, path


def deref(node, base: Path, seen=()):
    """A copy of node with every $ref inlined (for schema validation)."""
    if isinstance(node, dict):
        if "$ref" in node:
            ref = node["$ref"]
            key = (ref, base)
            if key in seen:
                return {}
            try:
                target, path = resolve(ref, base)
            except (KeyError, TypeError) as e:
                errors.append(f"{base.name}: $ref {ref} does not resolve ({e})")
                return {}
            return deref(target, path, seen + (key,))
        return {k: deref(v, base, seen) for k, v in node.items()}
    if isinstance(node, list):
        return [deref(v, base, seen) for v in node]
    return node


def dart_methods() -> set[str]:
    found = set()
    for f in REPOS.glob("*.dart"):
        for cls, body in re.findall(
            r"abstract interface class (\w+)[^{]*\{(.*?)\n\}", f.read_text(), re.S
        ):
            for m in re.findall(r"\b(\w+)\s*\(", body):
                found.add(f"{cls}.{m}")
    return found


def check_examples(schema, examples, where):
    for ex in examples:
        try:
            jsonschema.validate(ex, schema, cls=jsonschema.Draft202012Validator)
        except jsonschema.ValidationError as e:
            errors.append(f"{where}: example invalid: {e.message}")


def check_responses(ops: dict, folder: Path) -> str:
    files = sorted(folder.glob("*.jsonl"))
    if not files:
        errors.append(f"{folder}: no recorded responses (*.jsonl)")
        return ""
    seen: dict[str, set[str]] = {}
    for f in files:
        for n, line in enumerate(f.read_text().splitlines(), 1):
            rec = json.loads(line)
            oid, status = rec["operation"], str(rec["status"])
            where = f"{f.name}:{n} {oid} {status}"
            op = ops.get(oid)
            if op is None:
                errors.append(f"{where}: no such operationId in the spec")
                continue
            seen.setdefault(oid, set()).add(status)
            documented = op.get("responses", {})
            response = documented.get(status, documented.get("default"))
            if response is None:
                errors.append(f"{where}: status not documented")
                continue
            media = response.get("content", {}).get("application/json")
            if media is None:
                if rec["body"] is not None:
                    errors.append(f"{where}: documented without a body, but got one")
                continue
            if not rec["content_type"].startswith("application/json"):
                errors.append(f"{where}: Content-Type is {rec['content_type']!r}")
            try:
                jsonschema.validate(rec["body"], media.get("schema", {}),
                                    cls=jsonschema.Draft202012Validator)
            except jsonschema.ValidationError as e:
                path = "/".join(map(str, e.absolute_path)) or "body"
                errors.append(f"{where}: {path}: {e.message}")
    for oid, statuses in seen.items():
        missing = set(ops[oid].get("responses", {})) - statuses - {"default"}
        for status in sorted(missing):
            errors.append(f"{oid}: documented {status} was never produced by the contract tests")
    untested = sorted(set(ops) - set(seen))
    return (f" {sum(map(len, seen.values()))} recorded responses valid"
            f" ({len(seen)}/{len(ops)} operations"
            + (f"; not yet implemented: {', '.join(untested)}" if untested else "") + ").")


def main() -> int:
    args = sys.argv[1:]
    responses = None
    if args[:1] == ["--responses"] and len(args) == 2:
        responses = Path(args[1])
    elif args:
        sys.exit("usage: check.py [--responses DIR]")
    root_path = ROOT / "openapi.yaml"
    spec = deref(load(root_path), root_path)
    methods = dart_methods()
    op_ids = set()
    ops: dict[str, dict] = {}
    for route, item in spec.get("paths", {}).items():
        for verb in METHODS:
            op = item.get(verb)
            if not op:
                continue
            where = f"{verb.upper()} {route}"
            for key in ("operationId", "x-repository", "tags", "responses"):
                if key not in op:
                    errors.append(f"{where}: missing {key}")
            oid = op.get("operationId")
            if oid in op_ids:
                errors.append(f"{where}: duplicate operationId {oid}")
            op_ids.add(oid)
            ops[oid] = op
            repos = op.get("x-repository") or []
            for repo in [repos] if isinstance(repos, str) else repos:
                if repo not in methods:
                    errors.append(f"{where}: x-repository {repo} not found in Dart")
            bodies = [op.get("requestBody", {})] + list(op.get("responses", {}).values())
            for body in bodies:
                for media in body.get("content", {}).values():
                    schema = media.get("schema", {})
                    exs = [media["example"]] if "example" in media else []
                    exs += [e["value"] for e in media.get("examples", {}).values()
                            if isinstance(e, dict) and "value" in e]
                    check_examples(schema, exs, where)
    # Schema-level `examples`.
    def walk(node, where):
        if isinstance(node, dict):
            is_schema = "type" in node or "properties" in node
            if "examples" in node and isinstance(node["examples"], list) and is_schema:
                sub = {k: v for k, v in node.items() if k != "examples"}
                check_examples(sub, node["examples"], where)
            if "example" in node and is_schema:
                sub = {k: v for k, v in node.items() if k != "example"}
                check_examples(sub, [node["example"]], where)
            for k, v in node.items():
                walk(v, f"{where}.{k}")
        elif isinstance(node, list):
            for v in node:
                walk(v, where)
    walk(spec, "spec")
    recorded = check_responses(ops, responses) if responses else ""
    if errors:
        print("\n".join(sorted(set(errors))))
        return 1
    ops = len(op_ids)
    print(f"OK: {ops} operations, all refs resolve, examples valid, "
          f"x-repository matches Dart ({len(methods)} methods found)." + recorded)
    return 0


if __name__ == "__main__":
    sys.exit(main())
