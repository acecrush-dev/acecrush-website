#!/usr/bin/env bash
# build-docs.sh — 把 VitePress 文档站构建到官网的 /docs/ 下（ainnis.net/docs/...）
#
# 为什么要合到一起：
#   换牌后文档域名从 craft-docs.acecrush.dev 迁到 ainnis.net/docs，
#   两个域名分属两个 Vercel 项目时无法把路径挂到同一个 apex 下面，
#   所以在官网 build 之前把文档产物拷进 public/docs，一次构建一次发布。
#
# 依赖：文档源在同级仓库 ../acecrush-craft/app/docs（VitePress）
# 环境变量：
#   DOCS_SRC   文档源码目录（默认 ../acecrush-craft/app/docs）
#   DOCS_BASE  挂载路径（默认 /docs/）
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

DOCS_SRC="${DOCS_SRC:-$PROJECT_ROOT/../acecrush-craft/app/docs}"
DOCS_BASE="${DOCS_BASE:-/docs/}"
OUT_DIR="$PROJECT_ROOT/public/docs"

if [ ! -d "$DOCS_SRC" ]; then
  echo "  ⚠️  找不到文档源码: $DOCS_SRC（跳过 /docs 构建）"
  exit 0
fi

echo "==> build docs ($DOCS_SRC, base=$DOCS_BASE)"
cd "$DOCS_SRC"

if [ ! -d node_modules ]; then
  echo "  installing docs deps…"
  if [ -f pnpm-lock.yaml ]; then
    pnpm install --frozen-lockfile
  else
    npm install
  fi
fi

npm run docs:build -- --base "$DOCS_BASE"

echo "==> copy docs → public/docs"
rm -rf "$OUT_DIR"
mkdir -p "$(dirname "$OUT_DIR")"
cp -R "$DOCS_SRC/.vitepress/dist" "$OUT_DIR"

echo "  ✅ docs staged at public/docs ($(find "$OUT_DIR" -type f | wc -l | tr -d ' ') files)"
