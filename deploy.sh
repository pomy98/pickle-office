#!/bin/sh
# 쑥이 비서실 — GitHub Pages 배포 (권한이 열린 뒤 한 번 실행)
set -e
REPO=pomy98/pickle-office

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${REPO}.git"
git push -u origin main

# GitHub Pages 켜기 (main 브랜치 루트). 이미 켜져 있으면 PUT으로 갱신.
gh api -X POST "repos/${REPO}/pages" \
  -f "source[branch]=main" -f "source[path]=/" 2>/dev/null \
|| gh api -X PUT "repos/${REPO}/pages" \
  -f "source[branch]=main" -f "source[path]=/"

echo "--- Pages 설정 ---"
gh api "repos/${REPO}/pages" --jq '{status:.status,url:.html_url,branch:.source.branch,path:.source.path}' || true

echo "--- 최근 빌드 ---"
for i in 1 2 3 4 5 6 7 8 9 10; do
  gh api "repos/${REPO}/pages/builds/latest" --jq '{status:.status,created_at:.created_at,error:.error.message}' 2>/dev/null || true
  code=$(curl -s -o /dev/null -w '%{http_code}' "https://pomy98.github.io/pickle-office/")
  echo "HTTP $code"
  [ "$code" = "200" ] && break
  sleep 15
done
