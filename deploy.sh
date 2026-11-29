#!/usr/bin/env bash
# 한국사 퀴즈 페이지를 GitHub Pages로 배포한다.
# 전제: ojna1386-afk 계정에 공개 저장소 -korean-history-quiz- 가 이미 존재해야 한다.
#       (Pickle의 GitHub App에는 Administration 권한이 없어 저장소 생성이 불가)
set -u
OWNER=ojna1386-afk
REPO=-korean-history-quiz-
REMOTE="https://github.com/$OWNER/$REPO.git"

git remote remove origin 2>/dev/null
git remote add origin "$REMOTE"

echo "== push main =="
git push -u origin main 2>&1
echo "== push gh-pages (푸시 시 GitHub이 Pages를 자동 활성화함) =="
git push origin gh-pages 2>&1

echo "== pages 상태 =="
for i in 1 2 3 4 5 6; do
  if gh api "repos/$OWNER/$REPO/pages" --jq '.html_url+" source="+.source.branch+.source.path+" status="+(.status//"?")' 2>/dev/null; then
    break
  fi
  echo "  (아직 Pages 없음, 10초 대기 $i)"
  sleep 10
done

URL="https://$OWNER.github.io/$REPO/"
echo "== 접속 확인: $URL =="
for i in 1 2 3 4 5 6 7 8 9 10; do
  CODE=$(curl -s -o /tmp/pages_out.html -w '%{http_code}' "$URL")
  echo "  try $i: HTTP $CODE"
  if [ "$CODE" = "200" ]; then
    grep -o '<title>[^<]*</title>' /tmp/pages_out.html
    break
  fi
  sleep 15
done
