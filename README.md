# shoplab-gitops (Day 2)

GitOps repo ของ ShopLab: Argo CD อ่าน repo นี้แล้ว deploy เข้า k3s

```
bootstrap/root-app.yaml   App of Apps (ผู้เรียน kubectl apply เองใน Day 2 ขั้น C.2)
apps/shoplab-appset.yaml  ApplicationSet → shoplab-dev (overlays/dev → namespace shop-dev)
base/                     storefront (nginx) · catalog-api (nginx JSON) · orders-api (PostgREST) · postgres (StatefulSet)
overlays/dev              deploy จริง
overlays/prod             ดู diff เท่านั้น: kubectl kustomize overlays/prod
```

ใช้ public images (nginx, postgrest, postgres) ผู้เรียนไม่ต้อง build เอง

## เริ่มต้น
1. Fork repo นี้ (public) ไปที่บัญชี/Org ของคุณ แล้ว clone ใน Codespace
2. แทน `__GITOPS_REPO_URL__`, `__STUDENT_ID__`, `__LAB_DOMAIN__` ใน `apps/ overlays/ bootstrap/` ด้วย `sed` แล้ว commit + push (คู่มือ Day 2 ขั้น 0.4; หรือใช้ `bash personalize.sh user07 irobiz.net`)
3. หลังสร้าง k3s: `kubectl apply -f bootstrap/root-app.yaml` (คู่มือ Day 2 ขั้น C.2)

## Release v1.1 และ Rollback
1. แตก branch แล้วแก้ `overlays/dev/kustomization.yaml`: `newTag: 1.27-alpine` และ `SHOP_VERSION=v1.1`
2. เปิด PR → merge → Argo CD sync ให้อัตโนมัติ (ดูมุมขวาบนของหน้าร้าน)
3. Self-heal: `kubectl -n shop-dev scale deploy storefront --replicas=0` แล้วดู Argo CD คืนค่า
4. Rollback: `git revert <commit>` แล้ว push
