#!/usr/bin/env python3
"""PreToolUse hook (Bash) for the qa-engineer subagent.

Layer 2 of the QA write restriction (docs/AGENT_RULES.md 2.1). It inspects shell commands and blocks:
  * git commands that change repository state (commit, push, reset, branch, merge, ...),
    except reverting files to HEAD (`git restore <paths>`, `git checkout -- <paths>`),
  * file-writing commands (rm, mv, cp, tee, sed -i, redirections, ...) whose target is inside a git
    repository but outside game/tests/, tools/qa/, docs/qa/,
  * inline interpreter code that writes files (python -c "open(...,'w')", ...),
  * anything it cannot parse safely.
Writes outside any git repository (e.g. temporary files) are allowed.

This is a best-effort parser; Layer 3 (qa_change_audit.py) and the coordinator's integration gate
(tools/ci/qa_integration_gate.py) catch anything that slips through (e.g. a QA script writing files).

Exit codes: 0 = allow, 2 = block (stderr is shown to the agent).
"""
from __future__ import annotations

import json
import re
import shlex
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from qa_common import ALLOWED_PREFIXES, default_root, is_allowed_rel, rel_to_repo  # noqa: E402

SEPARATORS = {";", "&&", "||", "|", "&", "(", ")", "|&", ";;"}
REDIRECTS = {">", ">>", ">|", "&>", "&>>", "<>"}
WRAPPERS = {"sudo", "env", "time", "nohup", "nice", "command", "builtin", "exec", "stdbuf"}

# command -> how to find the written paths
ALL_ARGS = {"rm", "rmdir", "touch", "mkdir", "truncate", "shred", "unlink", "tee", "mv"}
SKIP_FIRST = {"chmod", "chown", "chgrp"}
LAST_ARG = {"cp", "ln", "install", "rsync", "scp"}
ALWAYS_BLOCK = {"dd", "patch", "tar", "unzip", "7z", "git-lfs", "mount", "chattr"}
INLINE_CODE = {"python": "-c", "python3": "-c", "node": "-e", "perl": "-e", "ruby": "-e", "php": "-r"}
SHELLS = {"bash", "sh", "zsh", "dash"}
WRITE_HINTS = re.compile(
    r"open\s*\(|write_text|write_bytes|\.write\s*\(|unlink|remove|rename|replace\s*\(|rmtree|shutil|"
    r"os\.system|subprocess|writeFile|appendFile|rmSync|fs\.|File\.write|>\s*\S"
)

GIT_READ_ONLY = {
    "status", "diff", "log", "show", "ls-files", "ls-tree", "rev-parse", "grep", "blame", "describe",
    "cat-file", "shortlog", "rev-list", "merge-base", "name-rev", "whatchanged", "help", "version",
}
GIT_OPTS_WITH_ARG = {"-C", "-c", "--git-dir", "--work-tree", "--namespace"}


class Blocked(Exception):
    pass


def is_dynamic(token: str) -> bool:
    return any(ch in token for ch in ("$", "`", "*", "?", "[", "{", "~"))


def check_target(token: str, base: Path, what: str) -> None:
    if token in ("/dev/null", "/dev/stdout", "/dev/stderr", "-"):
        return
    if is_dynamic(token):
        raise Blocked(f"{what}: cannot verify dynamic path '{token}' (variables, globs, ~ or substitutions)")
    rel = rel_to_repo(token, base)
    if rel is None:
        return  # outside any git repository (temp files) - allowed
    if not is_allowed_rel(rel):
        raise Blocked(f"{what}: '{token}' resolves to repository path '{rel or '.'}' outside {', '.join(ALLOWED_PREFIXES)}")


def split_segments(tokens: list[str]) -> list[list[str]]:
    segments: list[list[str]] = [[]]
    for tok in tokens:
        if tok in SEPARATORS:
            segments.append([])
        else:
            segments[-1].append(tok)
    return [s for s in segments if s]


def strip_redirects(seg: list[str], base: Path) -> list[str]:
    words: list[str] = []
    i = 0
    while i < len(seg):
        tok = seg[i]
        is_redirect = tok in REDIRECTS or tok in (">&", "<&", "<", "<<<")
        if is_redirect and words and words[-1].isdigit():
            words.pop()  # file-descriptor number, e.g. the "2" of "2>"
        if tok in REDIRECTS:
            if i + 1 >= len(seg):
                raise Blocked("redirection without target")
            check_target(seg[i + 1], base, f"output redirection '{tok}'")
            i += 2
            continue
        if tok in (">&", "<&"):
            target = seg[i + 1] if i + 1 < len(seg) else ""
            if not (target.isdigit() or target == "-"):
                check_target(target, base, f"output redirection '{tok}'")
            i += 2
            continue
        if tok in ("<", "<<<"):
            i += 2  # input only
            continue
        words.append(tok)
        i += 1
    return words


def unwrap(words: list[str]) -> list[str]:
    i = 0
    while i < len(words):
        w = words[i]
        if re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w):
            i += 1
        elif w in WRAPPERS:
            i += 1
            while i < len(words) and words[i].startswith("-"):
                i += 1
        elif w == "timeout":
            i += 1
            while i < len(words) and (words[i].startswith("-") or re.match(r"^\d+[smhd]?$", words[i])):
                i += 1
        elif w == "xargs":
            raise Blocked("xargs hides the real command arguments; run the command directly")
        else:
            break
    return words[i:]


def non_options(args: list[str]) -> list[str]:
    out: list[str] = []
    end_of_opts = False
    for a in args:
        if a == "--" and not end_of_opts:
            end_of_opts = True
            continue
        if not end_of_opts and a.startswith("-") and a != "-":
            continue
        out.append(a)
    return out


def check_git(args: list[str], base: Path) -> None:
    i = 0
    while i < len(args) and args[i].startswith("-"):
        i += 2 if args[i] in GIT_OPTS_WITH_ARG else 1
    if i >= len(args):
        return
    sub, rest = args[i], args[i + 1:]
    if sub in GIT_READ_ONLY:
        if sub == "diff" and any(r.startswith("--output") for r in rest):
            raise Blocked("git diff --output writes files")
        return
    if sub == "restore" and not any(r.startswith(("-s", "--source")) for r in rest):
        return  # reverting working-tree files to the index/HEAD is safe
    if sub == "checkout" and "--" in rest and rest.index("--") == 0:
        return  # `git checkout -- <paths>` reverts files
    if sub == "stash" and rest[:1] in (["list"], ["show"]):
        return
    if sub == "branch" and (not rest or all(r in ("-a", "-r", "-v", "-vv", "--list", "--show-current") for r in rest)):
        return
    if sub == "worktree" and rest[:1] == ["list"]:
        return
    raise Blocked(f"'git {sub}' changes repository state; QA may not commit, branch, reset or rewrite history")


def check_segment(seg: list[str], base: Path) -> Path:
    """Validate one simple command; returns the (possibly changed) working directory."""
    words = unwrap(strip_redirects(seg, base))
    if not words:
        return base
    cmd = Path(words[0]).name
    args = words[1:]

    if cmd in ("cd", "pushd"):
        target = non_options(args)[:1]
        if not target:
            return base
        if is_dynamic(target[0]):
            raise Blocked(f"cd to dynamic path '{target[0]}' cannot be verified")
        new = Path(target[0])
        return (new if new.is_absolute() else base / new).resolve()

    if cmd == "git":
        check_git(args, base)
    elif cmd in ALWAYS_BLOCK:
        raise Blocked(f"'{cmd}' is not allowed for QA (it can overwrite files)")
    elif cmd in ALL_ARGS:
        for p in non_options(args):
            check_target(p, base, cmd)
    elif cmd in SKIP_FIRST:
        for p in non_options(args)[1:]:
            check_target(p, base, cmd)
    elif cmd in LAST_ARG:
        targets = non_options(args)
        if targets:
            check_target(targets[-1], base, cmd)
    elif cmd in ("sed", "perl") and any(a == "-i" or a.startswith(("-i", "--in-place")) for a in args):
        files = non_options(args)
        if cmd == "sed" and not any(a in ("-e", "-f") or a.startswith("--expression") for a in args):
            files = files[1:]
        elif cmd == "perl":
            files = files[1:]
        for p in files:
            check_target(p, base, f"{cmd} -i")
    elif cmd == "find":
        if any(a in ("-delete", "-exec", "-execdir", "-ok", "-fprint", "-fprintf", "-fls") for a in args):
            raise Blocked("find with -delete/-exec/-fprint is not allowed for QA; use read-only find")
    elif cmd in ("curl", "wget"):
        for flag in ("-o", "--output", "-O", "--output-document"):
            if flag in args and args.index(flag) + 1 < len(args):
                check_target(args[args.index(flag) + 1], base, cmd)
    elif cmd in SHELLS and "-c" in args:
        idx = args.index("-c")
        if idx + 1 >= len(args):
            raise Blocked(f"{cmd} -c without command")
        check_command(args[idx + 1], base)
    elif cmd == "eval":
        check_command(" ".join(args), base)
    elif cmd in INLINE_CODE and INLINE_CODE[cmd] in args:
        idx = args.index(INLINE_CODE[cmd])
        code = args[idx + 1] if idx + 1 < len(args) else ""
        if WRITE_HINTS.search(code):
            raise Blocked(f"inline {cmd} code that may write files; put it in a script under tools/qa/ instead")
    return base


def check_command(command: str, base: Path) -> None:
    if re.search(r"<<-?\s*['\"]?\w+", command):
        raise Blocked("heredocs are not allowed for QA; use the Write tool for files under the QA paths")
    if "$(" in command or "`" in command or "<(" in command or ">(" in command:
        raise Blocked("command/process substitution cannot be verified; run the commands separately")
    lexer = shlex.shlex(command.replace("\n", " ; "), posix=True, punctuation_chars=";&|()<>")
    lexer.whitespace_split = True
    try:
        tokens = list(lexer)
    except ValueError as exc:
        raise Blocked(f"cannot parse command safely: {exc}") from exc
    cwd = base
    for seg in split_segments(tokens):
        cwd = check_segment(seg, cwd)


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        print("qa_bash_guard: invalid hook payload, blocking for safety", file=sys.stderr)
        return 2
    command = (payload.get("tool_input") or {}).get("command", "")
    if not command.strip():
        return 0
    try:
        check_command(command, default_root(payload) if not payload.get("cwd") else Path(payload["cwd"]).resolve())
    except Blocked as exc:
        print(
            f"QA bash guard: blocked - {exc}. QA may only write to {', '.join(ALLOWED_PREFIXES)} "
            "(docs/AGENT_RULES.md 2.1). Report developer-code fixes in docs/qa/bugs/.",
            file=sys.stderr,
        )
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
