#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
OUTPUT_DIR="$PROJECT_DIR/dist"

/usr/bin/time -p mkdir -p "$OUTPUT_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    /usr/bin/time -p npm ci
  else
    /usr/bin/time -p npm install
  fi
  has_build="$(/usr/bin/time -p node -e 'const p=require(process.argv[1]); process.stdout.write(p.scripts?.build ? "yes" : "no")' "$PROJECT_DIR/package.json")"
  if [[ "$has_build" == yes ]]; then
    /usr/bin/time -p npm run build
  fi
  if [[ -f "$OUTPUT_DIR/index.html" ]]; then
    : # Standard Vite output.
  elif [[ -f "$PROJECT_DIR/build/index.html" ]]; then
    OUTPUT_DIR="$PROJECT_DIR/build"
  elif [[ -f "$PROJECT_DIR/out/index.html" ]]; then
    OUTPUT_DIR="$PROJECT_DIR/out"
  else
    echo 'Build did not produce a supported static directory with index.html.' >&2
    exit 1
  fi
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  /usr/bin/time -p python3 -c 'import os, shutil, sys; src, dst = sys.argv[1:]; shutil.copy2(os.path.join(src, "index.html"), os.path.join(dst, "index.html")); [shutil.copytree(os.path.join(src, name), os.path.join(dst, name), dirs_exist_ok=True) for name in ("assets", "images", "sounds", "fonts") if os.path.isdir(os.path.join(src, name))]' "$PROJECT_DIR" "$OUTPUT_DIR"
elif [[ -f "$PROJECT_DIR/public/index.html" ]]; then
  /usr/bin/time -p python3 -c 'import shutil, sys; shutil.copytree(sys.argv[1], sys.argv[2], dirs_exist_ok=True)' "$PROJECT_DIR/public" "$OUTPUT_DIR"
else
  /usr/bin/time -p node -e 'const fs=require("node:fs"); const p=require("node:path"); fs.mkdirSync(process.argv[1],{recursive:true}); fs.writeFileSync(p.join(process.argv[1],"index.html"),`<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>PlayGround · Startup check</title><style>*{box-sizing:border-box}body{margin:0;min-height:100vh;display:grid;place-items:center;background:radial-gradient(ellipse at 50% 45%,#20212a,#090a0d 70%);color:#e8e5e0;font:16px/1.6 system-ui,sans-serif}.card{width:min(90vw,620px);padding:clamp(28px,6vw,56px);border:1px solid #494850;background:#101116dd;box-shadow:0 24px 100px #0009}small{color:#d2a55d;letter-spacing:.18em;text-transform:uppercase}h1{font-size:clamp(30px,7vw,52px);line-height:1.05;margin:18px 0}p{color:#b9b8bf}.dot{display:inline-block;width:9px;height:9px;border-radius:50%;background:#82c98a;margin-right:9px}</style><main class="card"><small><span class="dot"></span>Preview server online</small><h1>Project startup is ready.</h1><p>This workspace currently contains no application source or built index page. Add the project files, then restart to build and serve them from this directory.</p><p>Static output: <code>dist/</code></p></main></html>`)' "$OUTPUT_DIR"
fi

/usr/bin/time -p node -e 'const fs=require("node:fs"); const p="/home/runner/work/_temp/omgithub-web/deployment-output.json"; fs.mkdirSync(require("node:path").dirname(p),{recursive:true}); fs.writeFileSync(p,JSON.stringify({project:process.argv[1],directory:process.argv[2]}));' "$PROJECT_DIR" "$OUTPUT_DIR"
echo "Serving $OUTPUT_DIR on port $PORT"
/usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$OUTPUT_DIR"
