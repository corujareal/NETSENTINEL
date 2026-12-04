#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n netsentinel.sh
bash -n install-deps.sh
bash netsentinel.sh --version | grep -F 'NETSENTINEL 2.0.1'
bash netsentinel.sh --help | grep -F 'restart SERVICO'
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/nc" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CALLS"
MOCK
chmod +x "$tmp/nc"
export CALLS="$tmp/calls"
export PATH="$tmp:$PATH"
expect_invalid() {
    local rc=0
    bash netsentinel.sh "$@" >/dev/null 2>&1 || rc=$?
    [[ $rc -eq 2 ]] || { echo "Expected status 2, got $rc: $*"; exit 1; }
}
expect_invalid tcp -e 80
expect_invalid tcp localhost 0
expect_invalid tcp localhost 65536
expect_invalid tcp localhost abc
expect_invalid status --help
expect_invalid restart ../bad
expect_invalid http file:///etc/passwd
expect_invalid http https://user:pass@example.invalid
expect_invalid health extra
expect_invalid unknown
[[ ! -e "$CALLS" ]]
bash netsentinel.sh tcp localhost 080 >/dev/null
grep -Fx -- '-z -w 3 localhost 80' "$CALLS"
expect_invalid restart ssh.service < /dev/null
printf 'Smoke tests passed.\n'
