#!/bin/sh
set -eu

url=http://web/
expected='Web service ready for automated validation.'

if ! response=$(docker exec test-client wget -qO- -T 5 "$url"); then
    printf 'FAIL: test-client could not fetch %s\n' "$url" >&2
    exit 1
fi

if ! printf '%s\n' "$response" | grep -Fq "$expected"; then
    printf 'FAIL: response from %s is missing the expected page content\n' "$url" >&2
    exit 1
fi

printf 'PASS: test-client reached %s and verified the expected page content\n' "$url"
