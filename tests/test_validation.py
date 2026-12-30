import ipaddress
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

REQUIRED_FILES = [
    "versions.tf",
    "backend.tf.example",
    "main.tf",
    "vpc_endpoints.tf",
    "variables.tf",
    "outputs.tf",
    "Makefile",
    ".github/workflows/ci.yml",
    "examples/complete/main.tf",
    "examples/complete/variables.tf",
    "examples/complete/outputs.tf",
    "examples/complete/README.md",
]

REQUIRED_OUTPUTS = [
    "vpc_id",
    "vpc_cidr",
    "public_subnet_ids",
    "private_subnet_ids",
    "database_subnet_ids",
    "nat_gateway_ids",
    "igw_id",
    "route_table_ids",
    "flow_log_id",
]

SECRET_PATTERNS = [
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"ASIA[0-9A-Z]{16}"),
    re.compile(r"aws_secret_access_key\s*=\s*\"[^\"]+\""),
    re.compile(r"BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY"),
]


def _read_all_tf() -> str:
    tf_files = list(ROOT.glob("*.tf")) + list((ROOT / "examples" / "complete").glob("*.tf"))
    return "\n".join(path.read_text(encoding="utf-8") for path in sorted(tf_files))


def test_required_files_exist():
    missing = [rel for rel in REQUIRED_FILES if not (ROOT / rel).is_file()]
    assert not missing, f"Missing required files: {missing}"


def test_no_fake_healthcheck_script():
    assert not (ROOT / "scripts" / "healthcheck.sh").exists(), (
        "Stub scripts/healthcheck.sh must be removed"
    )


def test_no_hardcoded_credentials():
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".git" in path.parts or ".terraform" in path.parts:
            continue
        if path.suffix in {".jpg", ".png", ".svg"}:
            continue
        content = path.read_text(encoding="utf-8", errors="ignore")
        for pattern in SECRET_PATTERNS:
            assert not pattern.search(content), f"Potential secret found in {path}: {pattern.pattern}"


def test_default_vpc_cidr_is_valid():
    variables_tf = (ROOT / "variables.tf").read_text(encoding="utf-8")
    match = re.search(
        r'variable\s+"vpc_cidr"\s*\{[^}]*default\s*=\s*"([^"]+)"',
        variables_tf,
        re.DOTALL,
    )
    assert match, "variable vpc_cidr default not found in variables.tf"
    network = ipaddress.ip_network(match.group(1), strict=True)
    assert network.version == 4
    assert network.prefixlen <= 24, "Default VPC CIDR should be /24 or larger for multi-AZ subnetting"


def test_required_outputs_declared():
    outputs_tf = (ROOT / "outputs.tf").read_text(encoding="utf-8")
    for output_name in REQUIRED_OUTPUTS:
        assert re.search(rf'output\s+"{re.escape(output_name)}"\s*\{{', outputs_tf), (
            f"Missing output block: {output_name}"
        )


def test_core_resources_declared():
    tf_text = _read_all_tf()
    for resource in [
        'resource "aws_vpc" "main"',
        'resource "aws_internet_gateway" "main"',
        'resource "aws_subnet" "public"',
        'resource "aws_subnet" "private"',
        'resource "aws_subnet" "database"',
        'resource "aws_nat_gateway" "main"',
        'resource "aws_flow_log" "main"',
        'resource "aws_vpc_endpoint" "s3"',
        'resource "aws_vpc_endpoint" "dynamodb"',
    ]:
        assert resource in tf_text, f"Missing expected resource: {resource}"


def test_ci_and_makefile_have_no_fake_stubs():
    ci_text = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    assert "|| true" not in ci_text, "CI workflow must not mask failures with '|| true'"
    assert "terraform fmt -check" in ci_text
    assert "terraform validate" in ci_text
    assert "pytest" in ci_text

    makefile_text = (ROOT / "Makefile").read_text(encoding="utf-8")
    assert "|| true" not in makefile_text
    assert "terraform fmt" in makefile_text
    assert "terraform validate" in makefile_text
    assert "pytest" in makefile_text
