#!/usr/bin/env python3
"""Offline checker for EchoBox's shareable JSON profile examples."""

import argparse
import json
import re
import sys
from pathlib import Path
from uuid import UUID

LIMIT = 2_000_000
BUTTONS = {
    "power", "up", "left", "ok", "right", "down", "back",
    "volume_up", "home", "volume_down", "menu", "tv",
}
TRIGGERS = {"singleClick", "doubleClick", "longPress"}
ACTIONS = {
    "disabled", "escape", "returnKey", "commandCopy", "commandFind",
    "commandPreviousTab", "commandNextTab", "arrowUp", "arrowDown",
    "arrowLeft", "arrowRight", "pageUp", "pageDown", "scrollToTop",
    "scrollToBottom",
}
APP_ID = re.compile(r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+")


class ProfileError(ValueError):
    """A document falls outside the portable sample format."""


def require(condition, path, problem):
    if not condition:
        raise ProfileError(f"{path}: {problem}")


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, "$", "duplicate JSON key")
        result[key] = value
    return result


def fields(obj, path, required, optional=()):
    require(isinstance(obj, dict), path, "expected an object")
    missing = set(required).difference(obj)
    require(not missing, path, "missing " + ", ".join(sorted(missing)))
    require(not set(obj).difference(required, optional), path, "unsupported field in sample")


def choice(value, options, path):
    require(isinstance(value, str) and value in options, path,
            "expected one of " + ", ".join(sorted(options)))
    return value


def check_bindings(profile, path):
    bindings = profile["bindings"]
    modes = profile["holdModes"]
    require(isinstance(bindings, list) and 1 <= len(bindings) <= len(BUTTONS) * len(TRIGGERS),
            path + ".bindings", "expected 1–36 bindings")
    seen = set()
    for index, binding in enumerate(bindings):
        item = f"{path}.bindings[{index}]"
        fields(binding, item, {"button", "trigger", "configured"})
        button = choice(binding["button"], BUTTONS, item + ".button")
        trigger = choice(binding["trigger"], TRIGGERS, item + ".trigger")
        require((button, trigger) not in seen, item, "duplicate button and gesture")
        seen.add((button, trigger))
        configured = binding["configured"]
        fields(configured, item + ".configured", {"action"})
        choice(configured["action"], ACTIONS, item + ".configured.action")

    require(isinstance(modes, dict), path + ".holdModes", "expected an object")
    for key, mode in modes.items():
        choice(key, BUTTONS, path + ".holdModes")
        require(mode == "once", path + ".holdModes." + key, "only 'once' is supported in samples")
    return len(bindings)


def validate(data):
    """Return profile and binding counts. Never execute or import a profile."""
    require(len(data) <= LIMIT, "$", "file exceeds 2,000,000 bytes")
    try:
        doc = json.loads(data.decode("utf-8"), object_pairs_hook=unique_object)
    except ProfileError:
        raise
    except json.JSONDecodeError as exc:
        raise ProfileError(f"invalid JSON at line {exc.lineno}, column {exc.colno}") from exc
    except (ValueError, RecursionError) as exc:
        raise ProfileError("invalid UTF-8 JSON or excessive nesting") from exc

    fields(doc, "$", {"format", "version", "profiles"})
    require(doc["format"] == "xiaomi-rc003-button-profiles", "$.format", "unknown format")
    require(type(doc["version"]) is int and doc["version"] == 1, "$.version", "expected integer 1")
    profiles = doc["profiles"]
    require(isinstance(profiles, list) and 1 <= len(profiles) <= 100, "$.profiles",
            "expected 1–100 profiles")
    ids, apps = set(), set()
    total = 0
    for index, item in enumerate(profiles):
        path = f"$.profiles[{index}]"
        fields(item, path, {"id", "name", "bindings", "holdModes"}, {"applicationIDs"})
        uid = item["id"]
        try:
            normalized = str(UUID(uid)) if isinstance(uid, str) else None
        except ValueError:
            normalized = None
        require(normalized and uid.lower() == normalized, path + ".id", "expected a hyphenated UUID")
        require(normalized not in ids, path + ".id", "duplicate profile ID")
        ids.add(normalized)
        name = item["name"]
        require(isinstance(name, str) and name.isprintable() and 1 <= len(name.strip()) <= 80,
                path + ".name", "expected 1–80 printable characters")
        app_ids = item.get("applicationIDs", [])
        require(isinstance(app_ids, list) and len(app_ids) <= 50,
                path + ".applicationIDs", "expected an array of up to 50 app identifiers")
        for number, app_id in enumerate(app_ids):
            field = f"{path}.applicationIDs[{number}]"
            require(isinstance(app_id, str) and len(app_id) <= 255 and APP_ID.fullmatch(app_id),
                    field, "expected a bundle identifier such as com.apple.Preview")
            require(app_id not in apps, field, "app already assigned in this file")
            apps.add(app_id)
        total += check_bindings(item, path)
    return len(profiles), total


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", type=Path, nargs="+", help="JSON profile samples")
    errors = 0
    for path in parser.parse_args(argv).files:
        try:
            require(path.is_file(), "file", "expected a regular file")
            with path.open("rb") as stream:
                count, bindings = validate(stream.read(LIMIT + 1))
        except (OSError, ProfileError) as exc:
            problem = exc.strerror if isinstance(exc, OSError) else str(exc)
            print(f"ERROR  {path}: {problem}", file=sys.stderr)
            errors += 1
        else:
            print(f"OK  {path}  profiles={count}  bindings={bindings}")
    return int(errors > 0)


if __name__ == "__main__":
    sys.exit(main())
