#!/usr/bin/env bash
# posttool-canonical-tool-probe.sh — PostToolUse:Write|Edit advisory
#
# Pre-Build Check #1 / dependency-first: when a NEW script or plan/research/
# decision doc hand-rolls something in a well-trodden domain, nudge to run the
# 5-min "is there a canonical tool?" probe (PyPI / GitHub / REST) BEFORE building.
#
# Advisory only (exit 0). Suppressed by a "Dependency-checked:" / "Native-First:" /
# "Canonical-tool:" / "Dependency-first:" line. Disable with CANONICAL_TOOL_PROBE=off.
# Fires only when >=2 DISTINCT high-precision signals co-occur (single incidental
# mention of one term does not trip it) — tuned to avoid global-write noise.
#
# Evidence (2026-05-29, genomics PRS plan): two plan revisions hand-rolled PRS
# calibration stats (effect-allele dosage, LD variance, Gaussian-on-oligogenic) —
# all subtly wrong — before a 5-min probe found pgscatalog.calc, the maintained
# field-standard tool. Hardened after a tiny /critique flagged false-positive noise.

trap 'exit 0' ERR
[ "${CANONICAL_TOOL_PROBE:-on}" = "off" ] && exit 0

INPUT=$(cat)
printf '%s' "$INPUT" | python3 -c '
import sys, json, os, re
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
fp = d.get("file_path") or (d.get("tool_input") or {}).get("file_path") or ""
if not fp or not os.path.isabs(fp) or not os.path.isfile(fp):
    sys.exit(0)
base = os.path.basename(fp)
is_py = fp.endswith(".py")
is_doc = fp.endswith(".md") and re.search(r"/(plans|research|decisions|ops/plans|audit)/", fp)
if not (is_py or is_doc):
    sys.exit(0)
if re.search(r"(^|/)(test_|conftest|__pycache__|\.venv|node_modules|generated|vendor)", fp) or base.startswith("test_"):
    sys.exit(0)
try:
    txt = open(fp, encoding="utf-8", errors="ignore").read(65536)  # cap: 64KB
except Exception:
    sys.exit(0)
if re.search(r"(Dependency-checked|Native-First|Canonical-tool|Dependency-first)\s*:", txt, re.I):
    sys.exit(0)
if txt.count("\n") < 25:
    sys.exit(0)

# High-precision atomic signals (rarely appear incidentally). label -> pattern.
SIGNALS = [
    ("stats", r"z[-_ ]?score"), ("stats", r"\bpercentile"), ("stats", r"\bquantile"),
    ("stats", r"cholesky"), ("stats", r"\beigen(value|vector|decomp)"),
    ("stats", r"softmax"), ("stats", r"cosine[_ ]?similar"), ("stats", r"\bMCMC\b"),
    ("stats", r"\bgibbs\b"), ("stats", r"kalman"), ("stats", r"empirical[_ ]?cdf"),
    ("stats", r"mahalanobis"), ("stats", r"\bPCA\b|principal[_ ]?component"),
    ("stats", r"\b(ols|glm|logistic regression|ridge regression|lasso|cox proportional)\b"),
    ("bio", r"\bliftover\b"), ("bio", r"\bHWE\b"), ("bio", r"strand[_ ]?flip"),
    ("bio", r"allele[_ ]?freq"), ("bio", r"\bphred\b"), ("bio", r"\bcigar\b"),
    ("bio", r"effect[_ ]?allele"), ("bio", r"\bLD\b.{0,10}(prun|clump|matrix|panel)"),
    ("crypto", r"\bAES\b"), ("crypto", r"sha-?256"), ("crypto", r"\bHMAC\b"),
    ("crypto", r"\bJWT\b"), ("crypto", r"pbkdf2"), ("crypto", r"\bcipher\b"),
    ("algo", r"levenshtein"), ("algo", r"edit[_ ]?distance"), ("algo", r"bloom[_ ]?filter"),
    ("algo", r"\btrie\b"), ("algo", r"consistent[_ ]?hash"), ("algo", r"reservoir[_ ]?sampl"),
    ("parse", r"def\s+\w*parse_(vcf|gff|bed|sam|bam|fasta|fastq|csv|tsv|yaml|json|newick|pdb|cram)\b"),
]
hit_labels = []
nhits = 0
for label, pat in SIGNALS:
    if re.search(pat, txt, re.I):
        nhits += 1
        if label not in hit_labels:
            hit_labels.append(label)
if nhits < 2:   # require >=2 distinct signal matches — kills single-mention noise
    sys.exit(0)

# Build intent (docs need a verb; py with >=2 stats/algo signals is enough).
if is_doc:
    if not re.search(r"\b(implement|build|hand[- ]?roll|write (a )?custom|compute .* (ourselves|in[- ]house)|port the|reimplement|from scratch)\b", txt, re.I):
        sys.exit(0)

# Once per file per session: the same file drew this nudge up to 308 times (audit 2026-10-24).
import hashlib
seen = os.path.join("/tmp", "canonical-probe-" + (d.get("session_id") or "default"))
os.makedirs(seen, exist_ok=True)
mark = os.path.join(seen, hashlib.sha1(fp.encode()).hexdigest()[:16])
if os.path.exists(mark):
    sys.exit(0)
open(mark, "w").close()

doms = ", ".join(hit_labels)
print(
    "\U0001F50D Canonical-tool check (Pre-Build #1 / dependency-first): "
    f"{base} hand-rolls in well-trodden domain(s) [{doms}] ({nhits} signals). "
    "Before building, run the 5-min probe — PyPI / GitHub / vendor REST API — "
    "for a maintained tool that does it correctly. A solid dependency beats a "
    "subtly-wrong reimplementation (evidence: PRS calibration -> pgscatalog.calc). "
    "If you already checked, add a \"Dependency-checked: <searched / why building>\" "
    "line to silence this. (CANONICAL_TOOL_PROBE=off disables.)"
)
' 2>/dev/null
exit 0
