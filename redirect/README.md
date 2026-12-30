# acecrush.dev → ainnis.net 跳转项目

换牌 + 域名迁移后，老域名 `acecrush.dev`（含 `www.acecrush.dev`）不再直接托管站点，
统一 301 到新域名 `ainnis.net`。

## 这个目录干什么

一个**独立的 Vercel 静态项目**（只含 `vercel.json` 的重定向规则），专门服务老域名。
之所以独立于主站：主站仓库的 `vercel.json` 会被 `ainnis.net` 项目使用，
把跳转规则写进去会让 `ainnis.net` 自己 301 到自己（死循环）。

## 一次性部署步骤

```bash
cd redirect

# 1. 建一个 Vercel 项目（名字随意，例如 aincrush-redirect）
npx vercel link --yes --project ainnis-redirect

# 2. 把 acecrush.dev / www.acecrush.dev 指到这个项目
#    Vercel 控制台 → 项目 Settings → Domains → 添加这两个域名
#    （Vercel 会自动签 Let's Encrypt 证书，覆盖 apex + www）

# 3. Cloudflare DNS（zone = acecrush.dev）改成：
#    @    CNAME  cname.vercel-dns.com   （Cloudflare 根域自动 flatten）
#    www  CNAME  cname.vercel-dns.com
#    注意：apex 不要再指 A 76.76.21.21 —— 该 IP 实测 TCP 直连超时。

# 4. 部署
npx vercel deploy --prod --yes
```

## 验证

```bash
curl -sI https://acecrush.dev/craft | head -3      # 期望 301 → https://ainnis.net/craft
curl -sI https://www.acecrush.dev/ | head -3       # 期望 301 → https://ainnis.net/
```

## 注意

- 证书要覆盖 **apex + www 两个域名**，否则浏览器会报证书不匹配（之前 www 只有单域名证书）。
- `ainnis.net` 与 `www.ainnis.net` 需要挂在**同一个** Vercel 项目上，否则会出现证书不匹配。
