---
title: "wsl_Sign1n"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "SageMath", "Writeup"]
categories: ["Moectf"]
math: true
ShowToc: false
summary: "签到题：把题目给的代码丢进 SageMath，换个行跑一下就行。"
---

## 思路

这个东西没什么好说的：**去 SageMath 里面把代码敲进去，换行就可以了**。

## 一点补充

这题的关键不是算法，而是"用对工具"——题目给的代码是 **Sage** 语法，直接扔进普通 Python 是跑不起来的：

```python
# Sage 里能跑，Python 里会报错
R = IntegerModRing(97)
a = R(5)
a ^ 2
```

SageMath 是带数学库的 Python 外壳，`^`（幂）、`ZZ`、`matrix()`、`IntegerModRing()` 这些在原生 Python 里都不存在。

所以流程就是：

```bash
sage          # 进入交互式环境
```

然后把题目代码粘进去，回车。

> 结论：签到题，考的是"知道有 SageMath 这个工具"，不是密码学。
