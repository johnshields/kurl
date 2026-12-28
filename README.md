# kurl

Cross-platform music link resolver built with Flutter and Python on Cloudflare Workers. Paste a Spotify/Apple Music/Tidal/etc. link and get back the same track on Spotify, Apple Music, YouTube Music, SoundCloud, Beatport, Bandcamp, Amazon Music, Tidal or Deezer, resolved via ISRC/UPC matching with an Odesli fallback.

**[kurl.fromlost.com](https://kurl.fromlost.com)**

<img width="2196" height="1450" alt="image" src="https://github.com/user-attachments/assets/6aad45ca-9f3d-49e2-b9f4-28e68f1f8182" />


## Host your own

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/johnshields/kurl/tree/main/api)

1. Sign in to Cloudflare
2. Connect GitHub when asked
3. Set `KURL_API_KEY` to a long random string, the rest is optional
4. Deploy, then use the `workers.dev` URL it gives

## Components

- **api**: Cloudflare Workers Python service. Parses the source URL, resolves via ISRC/UPC against the source and target platform APIs (`via=isrc`/`upc`), falls back to a rescue-resolver chain (iTunes, Genius, Last.fm, DuckDuckGo search) for platforms without a native client, then Odesli, then a search-page deep-link (`via=search`). Results cached in KV; every kurl and page view logged to D1 for the `/admin` analytics console. Also handles accounts (OAuth via Spotify/SoundCloud/Google, or email/password) and friend-to-friend messaging with attached kurls.
- **app**: Flutter client (iOS, Android, Web). Share-sheet and universal-link intake, platform picker, result card, accounts, friends, and messaging. Calls `POST /api/kurl`.

All communication between app and api runs over the public HTTP API - see [.assets/API.md](.assets/API.md).

## Resolution Order

Fast path first, cheapest and most confident match wins:

1. KV cache hit
2. Direct ISRC/UPC lookup against source + target platform APIs
3. Rescue-resolver chain (target-specific)
4. Odesli fallback (by-id or by-url)
5. Search-page deep-link into the target platform

Full breakdown: [.assets/ISRC_KURLER.md](.assets/ISRC_KURLER.md).

## Running the Project

### Stack

- Python on Cloudflare Workers (Pyodide runtime), Cloudflare KV + D1
- Flutter (iOS, Android, Web)
- GitHub Actions (lint, deploy, smoke test)

### 1. Run the API

```bash
cd api
pip install uv
uv tool install workers-py
pywrangler dev
```

Serves on `http://localhost:8787`, live reload on file change.

### 2. Run the app

```bash
cd app
flutter pub get
flutter run
```

Debug builds probe `localhost:8787` and fall back to prod if the worker is offline.

## Commands

```
just reload          # Run API and app locally, opens the app in Chrome
just test            # Run API tests, optionally a path or -k filter
just env             # List Cloudflare secrets missing from api/.env
just deploy          # Deploy the Worker, then build and deploy web to Pages
just sql "<query>"   # Run SQL against remote D1
just logs            # Stream live Worker logs
```

## License

[MIT](LICENSE)
