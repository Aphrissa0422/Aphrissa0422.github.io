---
title: "CRT"
date: 2026-12-06
draft: false
tags: ["CRT", "中国剩余定理", "数论", "笔记"]
categories: ["手搓数学定理"]
math: true
ShowToc: false
summary: "自己写一遍 CRT：逐个凑 M/m 的逆元，把满足条件的数累加起来，最后对 M 取模。"
---

这个地方要用到上面的扩展欧几里得算法里面的内容，要引用那两个函数来计算。

## 代码（替代 `sympy.nthory.moduler import crt`）

```python
def CRT(a_list, m_list):
    M = 1
    for m in m_list:
        M *= m

    x = 0
    for i in range(len(a_list)):
        a = a_list[i]
        m = m_list[i]
        Mi = M // m
        ti = inverse(Mi, m)
        x += a * Mi * ti
    return x % M
```

虽然好像没有什么可以替代的，`sympy.nthory.moduler` 好像是 python 自带的库。

但是在记住这个名字之前，我可能都要用这个方法了。

## 原理

原理就是 CRT 的正常解法。

配凑一个满足条件的数累加即可。
