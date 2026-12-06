# 自定义域名配置指南

## 现状

目前**没有独立域名**，站点地址是 GitHub Pages 的默认地址：

```
https://aphirissa0422.github.io/
```

这个地址本身是固定的、永久的，只是“不好看”。想要 `blog.example.com` 这种，需要**注册一个域名**——域名是付费/申请制，别人没法替你“凭空生成”。

下面三条路，按成本从低到高。

---

## 方案 A：保持 GitHub Pages 默认地址（0 元，0 配置）

优点：免费、稳定、HTTPS 自动。
缺点：地址长，带用户名和仓库名。

**什么都不用做。**

---

## 方案 B：免费二级域名 `is-a.dev`（0 元，需要一次 PR）

`is-a.dev` 给开发者免费提供 `<name>.is-a.dev` 子域名，通过 GitHub PR 申请。

### 步骤

1. Fork 仓库 [is-a-dev/register](https://github.com/is-a-dev/register)
2. 在 `domains/` 下新建 `aphirissa.json`：

```json
{
  "owner": {
    "username": "Aphirissa0422",
    "email": "你的邮箱@example.com"
  },
  "records": {
    "CNAME": "aphirissa0422.github.io"
  }
}
```

3. 提交 PR，等待维护者合并（通常几天）
4. 合并后，在仓库里跑配置脚本：

```powershell
scripts\set-domain.cmd aphirissa.is-a.dev
```

5. GitHub 仓库 → Settings → Pages → Custom domain 填 `aphirissa.is-a.dev`，勾选 **Enforce HTTPS**

> 注意：GitHub Pages 的 CNAME 要指向 `aphirissa0422.github.io`，**不要带仓库名**。

---

## 方案 C：买一个正式域名（约 ¥10~70/年）

推荐在 **Cloudflare**、阿里云、腾讯云注册。

### 1. 加 DNS 记录

在域名服务商的控制台添加：

| 类型 | 名称 | 值 | TTL |
|---|---|---|---|
| CNAME | `blog`（或 `@` 表示根域名） | `aphirissa0422.github.io` | Auto |

### 2. 配置仓库

```powershell
scripts\set-domain.cmd blog.example.com
git add static/CNAME hugo.toml
git commit -m "chore: 绑定自定义域名"
git push
```

脚本会做两件事：

- 生成 `static/CNAME`（内容就是域名，Hugo 会原样发布到站点根目录）
- 把 `hugo.toml` 的 `baseURL` 改成 `https://blog.example.com/`

### 3. GitHub Pages 设置

Settings → Pages → **Custom domain** 填 `blog.example.com` → Save → 等 DNS 检查通过 → 勾 **Enforce HTTPS**。

### 4. 验证

```powershell
nslookup blog.example.com
```

能看到指向 `aphirissa0422.github.io` 就对了。首次生效可能要几分钟到几小时。

---

## 常见问题

| 现象 | 原因 |
|---|---|
| 访问 404 | `static/CNAME` 内容写错（不能带 `https://`、不能带路径） |
| CSS 加载不出来 | `baseURL` 没改成新域名 |
| 提示 “Domain is not properly configured” | DNS 还没生效，或 CNAME 指向了带仓库名的地址 |
| 换域名后旧链接失效 | `baseURL` 变了，旧路径不会自动跳转 |

## 注意

- **一个仓库只能绑一个自定义域名**；
- 绑了域名后，`username.github.io/repo/` 仍可访问，但会跳转到新域名（GitHub 的行为）；
- 想同时保留子路径访问，别在 Pages 设置里填域名即可。
