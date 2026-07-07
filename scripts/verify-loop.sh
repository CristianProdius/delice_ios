#!/usr/bin/env bash
set -euo pipefail

IOS_ROOT="${IOS_ROOT:-/private/tmp/delice-ios-loop}"
BACKEND_ROOT="${BACKEND_ROOT:-/private/tmp/delice-backend-loop}"
LOOP_CACHE_ROOT="${LOOP_CACHE_ROOT:-/private/tmp/delice-loop-cache}"
NODE22_BIN="${NODE22_BIN:-/Users/cristian/.nvm/versions/node/v22.21.1/bin}"

mkdir -p \
  "${LOOP_CACHE_ROOT}/clang-module-cache" \
  "${LOOP_CACHE_ROOT}/tmp"

export CLANG_MODULE_CACHE_PATH="${LOOP_CACHE_ROOT}/clang-module-cache"
export DARWIN_USER_CACHE_DIR="${LOOP_CACHE_ROOT}/"
export TMPDIR="${LOOP_CACHE_ROOT}/tmp/"

if [ -x "${NODE22_BIN}/node" ]; then
  export PATH="${NODE22_BIN}:${PATH}"
fi

echo "== iOS package tests =="
for package in \
  DesignSystem \
  Networking \
  AppCore \
  AuthFeature \
  CatalogFeature \
  LessonsFeature \
  ShopFeature \
  ProfileFeature \
  AIAssistantFeature
do
  if [ -f "${IOS_ROOT}/Packages/${package}/Package.swift" ]; then
    if find "${IOS_ROOT}/Packages/${package}/Tests" -type f -name '*.swift' >/dev/null 2>&1; then
      if [ -n "$(find "${IOS_ROOT}/Packages/${package}/Tests" -type f -name '*.swift' -print -quit)" ]; then
        echo "-- swift test ${package}"
        swift test --package-path "${IOS_ROOT}/Packages/${package}"
      else
        echo "-- swift build ${package} (no tests)"
        swift build --package-path "${IOS_ROOT}/Packages/${package}"
      fi
    else
      echo "-- swift build ${package} (no tests)"
      swift build --package-path "${IOS_ROOT}/Packages/${package}"
    fi
  fi
done

echo "== Backend dependency check =="
if [ ! -d "${BACKEND_ROOT}/node_modules" ]; then
  echo "-- pnpm install --frozen-lockfile"
  (cd "${BACKEND_ROOT}" && pnpm install --frozen-lockfile)
fi

echo "== Backend mobile/API checks =="
(cd "${BACKEND_ROOT}" && pnpm --filter @delice/product typecheck)
(cd "${BACKEND_ROOT}" && pnpm exec vitest run \
  apps/product/src/app/api/mobile \
  apps/product/src/lib/mobile \
  packages/contracts/src/core)

echo "== Git worktree status =="
git -C "${IOS_ROOT}" status --short
git -C "${BACKEND_ROOT}" status --short

echo "Verification complete."
