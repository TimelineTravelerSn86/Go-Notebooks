"""gonbfmt: gofmt for Go files and GoNB notebook cells (stdin to stdout)."""
import re
import subprocess
import sys

SCRIPT_MAGICS = ("%%bash", "%%sh", "%%script", "%%gx")
MAIN = re.compile(r"^(%%|%main)(\s|$)")


def gofmt(code):
    if not code.strip():
        return ""
    result = subprocess.run(["gofmt"], input=code, capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit(result.stderr.strip() or "gofmt failed")
    return result.stdout.rstrip("\n")


def format_segment(lines):
    """Format Go lines, keeping GoNB's % and ! command lines as they are."""
    kept, code, continued = [], [], False
    for line in lines:
        if continued or line.startswith(("!", "%")):
            continued = line.endswith("\\")
            code.append(f"//gonbfmt:{len(kept)}")
            kept.append(line)
        else:
            code.append(line)
    out = gofmt("\n".join(code) + "\n")
    return re.sub(r"(?m)^[ \t]*//gonbfmt:(\d+)$", lambda m: kept[int(m[1])], out)


def format_source(src):
    lines = src.split("\n")
    first = next((i for i, line in enumerate(lines) if line.strip()), None)
    if first is None:
        return src
    words = lines[first].split()
    if words[0] == "%%writefile":
        if not words[-1].endswith(".go"):
            return src
        body = gofmt("\n".join(lines[first + 1:]))
        return "\n".join(lines[: first + 1] + [body])
    if words[0] in SCRIPT_MAGICS:
        return src
    if any(re.match(r"package \w+", line) for line in lines):
        return gofmt(src)
    main = next((i for i, line in enumerate(lines) if MAIN.match(line)), None)
    if main is None:
        return format_segment(lines)
    head = format_segment(lines[:main])
    parts = [head, ""] if head else []
    return "\n".join(parts + [lines[main], format_segment(lines[main + 1:])])


if __name__ == "__main__":
    source = sys.stdin.read()
    formatted = format_source(source).rstrip("\n")
    sys.stdout.write(formatted + ("\n" if source.endswith("\n") else ""))
