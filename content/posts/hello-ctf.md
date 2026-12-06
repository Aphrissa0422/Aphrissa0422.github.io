---
title: "开博第一篇：为什么要写 CTF 笔记"
date: 2026-12-06
draft: false
tags: ["随笔", "CTF"]
categories: ["随笔"]
math: false
summary: "博客搭好了，第一件事是写清楚：这里会放什么，以及为什么值得写。"
---

## 这个博客是干什么的

搭这个站，主要是为了把打过的题、踩过的坑、想明白的知识点**存档**。

以前的做法是：题目做完，脚本扔在 `Downloads` 里，过两周连文件名都不认识。
后来发现，真正值钱的不是 flag，而是**解题时的那条思路**——为什么想到这个方向、在哪一步卡住、怎么绕过去的。

## 打算写三类内容

1. **Writeup**：完整题目 + 分析 + 脚本 + flag，按比赛归档；
2. **知识点**：RSA 的各种攻击、数论工具、流密码……整理成能查的形状；
3. **踩坑**：环境配置、工具报错、那些"明明很简单却卡两小时"的瞬间。

## 一个写笔记的小原则

> 写给自己三个月后看。

所以每篇尽量做到：

- 给出**可复现的完整脚本**，不是伪代码；
- 写清楚**为什么这么做**，而不只是"这么做就对了"；
- 记下**失败的方向**——那些走不通的路，往往比成功的更有信息量。

## 代码块示例

```python
from Crypto.Util.number import long_to_bytes

flag = b"Hello, Crypto World!"
print(long_to_bytes(int.from_bytes(flag, "big")))
```

数学公式也支持（`math: true`）：

$$c \equiv m^e \pmod n$$

## 接下来

先把手上几道题的 writeup 补完：

- [共模攻击：两个相近的指数](/posts/rsa-common-modulus/)
- [费马分解：当 p 和 q 挨得太近](/posts/rsa-fermat/)
- [单字节异或：256 种可能](/posts/single-byte-xor/)

慢慢更，不急。
