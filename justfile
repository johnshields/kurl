# pywrangler proxies to wrangler, which needs node 24
export PATH := "/opt/homebrew/opt/node@24/bin:" + env_var("PATH")

# Run API and app together
reload: env
    #!/usr/bin/env zsh
    trap 'kill 0' EXIT INT
    (cd api && pywrangler dev) &
    app_log=$(mktemp)
    (cd app && flutter run -d web-server --web-port 5173 | tee $app_log) &
    until curl -sf -o /dev/null localhost:8787/api && grep -q 'is being served at' $app_log; do sleep 1; done
    open -a "Google Chrome" http://localhost:5173
    print "\nAPI: http://localhost:8787\nApp: http://localhost:5173\n"
    wait

# List Cloudflare secrets missing from api/.env
env:
    @cd api && pywrangler secret list --format json 2>/dev/null | python3 -c "import json, sys; t = sys.stdin.read(); have = {l.split('=')[0].strip() for l in open('.env') if '=' in l}; missing = [s['name'] for s in json.loads(t[t.index('['):]) if s['name'] not in have]; print('Missing in api/.env:\n' + '\n'.join('  ' + m for m in missing) if missing else 'api/.env has every Cloudflare secret')"

# Deploy the Worker, then build and deploy web to Pages
deploy:
    cd api && pywrangler deploy
    cd app && flutter build web --release
    wrangler pages deploy app/build/web --project-name kurl-web

# Run SQL against remote D1
sql query:
    cd api && pywrangler d1 execute kurl --remote --command="{{query}}"

# Stream live Worker logs
logs:
    cd api && pywrangler tail

# Run API tests, optionally a path or -k filter
test *args:
    cd api && uv run --no-project --with . --with pytest --with pytest-asyncio pytest -q {{args}}
