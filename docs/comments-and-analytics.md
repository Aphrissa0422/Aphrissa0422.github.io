# 评论与访问统计：怎么把占位符填成真 ID

代码已经全部接好了，**只差三个 ID**。填进去就生效，不填就完全不输出（不会报错、不会拖慢页面）。

---

## 一、giscus 评论（GitHub Discussions）

### 1. 前置条件

- 仓库必须是 **public**；
- 仓库要开启 **Discussions**：Settings → Features → 勾选 Discussions。

### 2. 安装 giscus App

打开 <https://github.com/apps/giscus> → Install → 选择你的仓库 `Aphrissa0422.github.io`。

### 3. 拿两个 ID

打开 <https://giscus.app>，按顺序填：

| 字段 | 填什么 |
|---|---|
| Repository | `Aphrissa0422/Aphrissa0422.github.io` |
| Discussion category | 选 `General`（或自己新建一个 `Comments`） |
| Mapping | `pathname` |
| Theme | 随便选，代码里会跟随站点深浅色 |

页面下方会生成一段 `<script>`，里面有：

```html
data-repo-id="R_kgDOxxxxxxx"
data-category-id="DIC_kwDOxxxxxxxx"
```

### 4. 填进配置

`hugo.toml`：

```toml
[params.giscus]
  repo = "Aphrissa0422/Aphrissa0422.github.io"
  repoId = "R_kgDOxxxxxxx"
  category = "General"
  categoryId = "DIC_kwDOxxxxxxxx"
```

保存后重新构建，文章底部就会出现评论区，**且会跟随站点的深/浅色切换**。

> 验证：本地 `hugo server` 打开任意文章，滚到底部。

---

## 二、访问统计

两种都支持，**可以只填一个**。

### 方案 A：Umami（推荐，轻量、隐私友好）

1. 注册 <https://cloud.umami.is>（免费额度够个人博客）；
2. Add website，填你的域名 `aphrissa0422.github.io`；
3. 复制 **Website ID**（一串 UUID）；
4. 写进配置：

```toml
[params.umami]
  websiteId = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
  src = "https://cloud.umami.is/script.js"
```

想自建就把 `src` 换成你自己的 Umami 地址。

### 方案 B：Google Analytics 4

1. <https://analytics.google.com> 建媒体资源；
2. 拿到 **Measurement ID**（形如 `G-ABCDE12345`）；
3. 写进配置：

```toml
[params.ga4]
  id = "G-ABCDE12345"
```

> 两者可以同时开，但没必要；国内访问 GA 可能较慢，Umami 更稳。

---

## 二点五、不蒜子（默认已开启，零配置）

hugo.toml 里：

```toml
[params.busuanzi]
  enable = true
```

开启后：

- 每篇文章底部显示「本文已被阅读 N 次」
- 页脚显示「访问 N 次 · 访客 N 人」

数据来自公开的不蒜子服务，**不用注册、不用填 ID**。
不想要就把 enable 改成 alse。

## 三、文章配图

图片放在 `static/images/`，文章里这样引用：

```markdown
{{</* figure src="/images/xxx.png" align="center" caption="图注写这里" */>}}
```

或者普通 Markdown：

```markdown
![图注](/images/xxx.png)
```

已内置三张示意图：

- `diagram-fermat.png`（费马分解）
- `diagram-common-modulus.png`（共模攻击）
- `diagram-lfsr.png`（LFSR 结构）

### 生成新配图

改 `D:\tools\sage_install\gen_diagrams.py` 里的绘制函数，然后：

```powershell
& "D:\tools\python 314\python.exe" -X utf8 D:\tools\sage_install\gen_diagrams.py
```

> 画图用的是系统字体 `msyh.ttc`，**避免使用 ⌈⌉、下标 ₁₂、⟹ 这类雅黑缺字形的符号**，会显示成方框。

---

## 四、检查清单

| 项 | 怎么确认 |
|---|---|
| 评论区出现 | 文章底部有 “Comments” 标题和输入框 |
| 评论能提交 | 用 GitHub 登录后发一条，刷新还在 |
| 统计生效 | Umami/GA 后台能看到实时访问 |
| 图片显示 | 刷新文章页，图注在图片下方 |
