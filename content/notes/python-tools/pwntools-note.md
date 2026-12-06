---
title: "pwntools 入门笔记"
date: 2026-12-06
draft: false
tags: ["pwntools", "Python", "工具"]
categories: ["Python工具"]
math: false
ShowToc: false
summary: "打交互题绕不开 pwntools：连上服务、等提示、发数据、收结果。"
---

## 为什么要写脚本

既然我们知道了怎么解题，那么就可以编写程序。

我一开始的思路是这样的：只要运用乘法同态的方法拆出两个数，把那两个数给输入进去分别加密，然后把得出来的数放进去相乘就可以得出解。

但是事实证明我错了。

我的 nc 不知道为什么一直抽风，加密完一个数字以后就直接退了。

于是 RSA 的参数一直全部随机生成。

算了，找 deepseek 学习新工具 pwntool 去了。

## 常用函数

请注意：pwntool 工具中需要输入 **bytes** 形式的文本。

前面需要导入一个 `context.log_level = "info"` 来打印收发数据，如果坏了把 `info` 换 `debug` 看 bug 在哪。

```python
io = remote(HOST, PORT)   # 抓域名
```

| 函数 | 作用 |
|---|---|
| `io.recvuntil()` | 等待菜单响应 |
| `io.sendline()` | 发送一个信息给网站 |
| `io.recvline()` | 读取那一行的文本 |
| `io.recvall(timeout=k)` | 读取网站后 k 秒内的信息 |
