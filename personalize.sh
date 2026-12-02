#!/usr/bin/env bash
# รันครั้งเดียวหลัง fork: ใส่ URL ของ repo, Student ID และโดเมน แล้ว commit + push
# ใช้: bash personalize.sh user07 irobiz.net
# ใน Codespace: รัน unset GITHUB_TOKEN; gh auth login -w -s repo,workflow; gh auth setup-git ก่อน (token ของ Codespace push ไป fork นี้ไม่ได้)
set -euo pipefail
SID=${1:?usage: $0 <student-id> <lab-domain>}
DOMAIN=${2:-irobiz.net}
[[ "$SID" =~ ^user[0-9][0-9]$ ]] || { echo "student id ต้องเป็น userNN เช่น user07"; exit 1; }
REPO_URL=$(git remote get-url origin | sed -E 's#git@github.com:#https://github.com/#')
{ grep -rl --include='*.yaml' -e __GITOPS_REPO_URL__ -e __STUDENT_ID__ -e __LAB_DOMAIN__ apps overlays bootstrap || true; } | while read -r f; do
  sed -i -e "s#__GITOPS_REPO_URL__#$REPO_URL#g" -e "s#__STUDENT_ID__#$SID#g" -e "s#__LAB_DOMAIN__#$DOMAIN#g" "$f"
done
git add -A && git commit -m "personalize ShopLab for $SID"
git push || { echo "push ไม่ผ่าน (403?): รัน unset GITHUB_TOKEN; gh auth login -w -s repo,workflow; gh auth setup-git แล้วรัน git push อีกครั้ง"; exit 1; }
echo "เสร็จ: $REPO_URL ($SID, $DOMAIN)"
