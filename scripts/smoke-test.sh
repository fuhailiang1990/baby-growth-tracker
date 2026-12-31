#!/usr/bin/env bash
# 宝宝成长记 - 本地冒烟测试
# 用法: bash scripts/smoke-test.sh
# 校验: 静态资源完整性 / 内联 JS 语法 / manifest 合法性 / 本地 HTTP 可达性
set -u
cd "$(dirname "$0")/.." || exit 1

NODE_BIN="${NODE_BIN:-/home/fuhailiang/.workbuddy/binaries/node/versions/22.22.2/bin/node}"
[ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
PY_BIN="${PY_BIN:-python3}"
FAIL=0
ok()   { echo "  [PASS] $1"; }
bad()  { echo "  [FAIL] $1"; FAIL=1; }

echo "== 1. 关键文件存在 =="
for f in index.html sw.js manifest.json icon-192.png icon-512.png \
         vendor/firebase-app-compat.js vendor/firebase-auth-compat.js vendor/firebase-database-compat.js; do
  [ -s "$f" ] && ok "$f" || bad "缺少或为空: $f"
done

echo "== 2. manifest.json 合法性 =="
if "$PY_BIN" - <<'EOF'
import json,sys
m=json.load(open('manifest.json',encoding='utf-8'))
for k in ('name','short_name','start_url','display','icons'):
    assert k in m, f'missing {k}'
assert len(m['icons'])>=2
print('  manifest keys:', ', '.join(m.keys()))
EOF
then ok "manifest.json 解析通过"; else bad "manifest.json 解析失败"; fi

echo "== 3. JS 语法检查 =="
TMP_DIR="$(mktemp -d)"
if [ -n "$NODE_BIN" ]; then
  "$NODE_BIN" --check sw.js >/dev/null 2>&1 && ok "sw.js 语法通过" || bad "sw.js 语法错误"
  # 抽取 index.html 内联 <script>（无 src）逐个做语法检查
  "$PY_BIN" - "$TMP_DIR" <<'EOF'
import re,sys,os
html=open('index.html',encoding='utf-8').read()
blocks=re.findall(r'<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>', html, re.S)
out=sys.argv[1]
for i,b in enumerate(blocks):
    open(os.path.join(out,f'inline_{i}.js'),'w',encoding='utf-8').write(b)
print(f'  inline script blocks: {len(blocks)}')
EOF
  for js in "$TMP_DIR"/inline_*.js; do
    [ -e "$js" ] || continue
    if "$NODE_BIN" --check "$js" >/dev/null 2>&1; then ok "$(basename "$js") 语法通过"; else bad "$(basename "$js") 语法错误"; fi
  done
else
  echo "  [SKIP] 未找到 node，跳过语法检查"
fi

echo "== 4. Service Worker 缓存版本 =="
grep -oE "const CACHE_NAME = '[^']+'" sw.js || bad "未找到 CACHE_NAME"

echo "== 5. 本地 HTTP 冒烟 =="
PORT=8799
"$PY_BIN" -m http.server "$PORT" >/dev/null 2>&1 &
HTTP_PID=$!
trap 'kill $HTTP_PID 2>/dev/null; rm -rf "$TMP_DIR"' EXIT
sleep 1
for p in index.html sw.js manifest.json icon-192.png icon-512.png vendor/firebase-app-compat.js; do
  code=$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/$p")
  [ "$code" = "200" ] && ok "GET /$p -> 200" || bad "GET /$p -> $code"
done
curl -s --noproxy '*' "http://127.0.0.1:$PORT/index.html" | grep -q '<title>宝宝成长记</title>' && ok "页面标题正确" || bad "页面标题异常"

echo "== 6. 数据兼容性红线检查 =="
# Firebase 配置、同步码 key 不应被随意改动
grep -q "babyTrackerSyncCode" index.html && ok "同步码存储键存在" || bad "同步码存储键缺失"
grep -q "firebaseConfig" index.html && ok "Firebase 配置存在" || bad "Firebase 配置缺失"

echo
if [ "$FAIL" = "0" ]; then echo "全部通过 ✅"; else echo "存在失败项 ❌"; fi
exit "$FAIL"
