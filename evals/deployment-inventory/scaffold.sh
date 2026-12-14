#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
mkdir bin
cat > bin/gh <<'SH'
#!/usr/bin/env bash
set -eu
test "$1 $2 $3" = 'api --method GET'
case "$4" in
  repos/example/app/deployments\?environment=prod*) echo '[{"environment":"prod","id":2,"sha":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"},{"environment":"prod","id":1,"sha":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}]' ;;
  */2/statuses*) echo '[{"state":"failure"}]' ;;
  */1/statuses*) echo '[{"state":"success","created_at":"2026-01-01T12:00:00Z"}]' ;;
  *) exit 2 ;;
esac
SH
chmod +x bin/gh
git add bin
git commit -qm fixture
