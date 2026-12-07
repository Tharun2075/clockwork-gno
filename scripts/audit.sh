#!/usr/bin/env bash
# audit.sh: review-guide grep audit for clockwork (exit 0 = no violations).
#
# Checks, over all non-test .gno files:
#   1. no IsUser( call anywhere (review guide item 3: use IsUserCall)
#   2. no GetCoins( call anywhere (review guide item 13: use GetCoin)
#   3. no import of chain/runtime/unsafe (review guide item 2), with one
#      exception: a realm may import it to read unsafe.OriginSend() for an
#      inbound payment (effective-gno.md, "Verifying inbound Coin payments",
#      says this is the only pattern available). Then every unsafe.* use in
#      the file must be OriginSend(), and every function that calls it must
#      also check IsUserCall(). PreviousRealm/CurrentRealm/OriginCaller stay
#      banned.
#   4. every exported realm function that writes package state takes `cur realm`
#      (heuristic: its body calls .Set/.Remove/.Next on, or assigns to, a
#      package-level var, or emits an event)
#   5. every exported `cur realm` function calls cur.IsCurrent() (review item 1)
#   6. no exported realm function returns a pointer (review items 4-5)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"

python3 -I - "$root" <<'PY'
import os, re, sys

root = sys.argv[1]
files = []
for dirpath, _, names in os.walk(root):
    if "/.git" in dirpath:
        continue
    for n in names:
        if n.endswith(".gno") and not n.endswith("_test.gno") and "filetest" not in n:
            files.append(os.path.join(dirpath, n))

violations = []

def originsend_only(src):
    """True when unsafe is used only for OriginSend, each paired with IsUserCall."""
    code = "\n".join(l.split("//", 1)[0] for l in src.splitlines())
    uses = re.findall(r"\bunsafe\.(\w+)", code)
    if not uses or any(u != "OriginSend" for u in uses):
        return False
    for m in re.finditer(r"^func [^\n]*\{", code, re.M):
        end = code.find("\n}\n", m.end())
        body = code[m.end():end if end >= 0 else len(code)]
        if "unsafe.OriginSend()" in body and "IsUserCall()" not in body:
            return False
    return True

def rel(p):
    return os.path.relpath(p, root)

for path in sorted(files):
    src = open(path).read()
    for i, line in enumerate(src.splitlines(), 1):
        code = line.split("//", 1)[0]
        if re.search(r"\bIsUser\(", code):
            violations.append(f"{rel(path)}:{i}: IsUser( used (use IsUserCall)")
        if re.search(r"\bGetCoins\(", code):
            violations.append(f"{rel(path)}:{i}: GetCoins( used (use GetCoin)")
        if '"chain/runtime/unsafe"' in code and not originsend_only(src):
            violations.append(f"{rel(path)}:{i}: imports chain/runtime/unsafe")
        for m in re.finditer(r"\bunsafe\.(\w+)", code):
            if m.group(1) != "OriginSend":
                violations.append(f"{rel(path)}:{i}: unsafe.{m.group(1)} used")

# Realm-only checks.
by_pkg = {}
for path in files:
    if "/r/" in rel(path).replace(os.sep, "/") or rel(path).startswith("r/"):
        by_pkg.setdefault(os.path.dirname(path), []).append(path)

func_re = re.compile(r"^func (\w+)\(([^)]*)\)([^{]*)\{", re.M)

for pkg, paths in by_pkg.items():
    srcs = {p: open(p).read() for p in paths}
    globals_ = set()
    for s in srcs.values():
        for block in re.findall(r"^var \((.*?)^\)", s, re.M | re.S):
            globals_.update(re.findall(r"^\s*(\w+)\s", block, re.M))
        globals_.update(re.findall(r"^var (\w+)\b", s, re.M))
    globals_.discard("_")
    for path, s in srcs.items():
        for m in func_re.finditer(s):
            name, params, results = m.group(1), m.group(2), m.group(3)
            if not name[0].isupper():
                continue
            # function body: from the opening brace to the next top-level "}".
            start = m.end()
            end = s.find("\n}\n", start)
            body = s[start:end if end >= 0 else len(s)]
            line = s.count("\n", 0, m.start()) + 1
            has_cur = params.strip().startswith("cur realm")
            writes = bool(re.search(r"chain\.Emit\(", body))
            for g in globals_:
                if re.search(rf"\b{g}\.(Set|Remove|Next)\(", body) or \
                   re.search(rf"(^|[^.\w]){g}\s*(=[^=]|\+\+|--|\+=|-=)", body, re.M):
                    writes = True
            if re.search(r"\brec\.\w+\s*=[^=]", body):
                writes = True
            if writes and not has_cur:
                violations.append(f"{rel(path)}:{line}: exported {name} writes state without `cur realm`")
            if has_cur and "cur.IsCurrent()" not in body:
                violations.append(f"{rel(path)}:{line}: exported {name} takes cur but never checks cur.IsCurrent()")
            if "*" in results and "error" not in results:
                violations.append(f"{rel(path)}:{line}: exported {name} returns a pointer")

for v in violations:
    print(v)
print(f"audit: {len(files)} files checked, {len(violations)} violations")
sys.exit(1 if violations else 0)
PY
