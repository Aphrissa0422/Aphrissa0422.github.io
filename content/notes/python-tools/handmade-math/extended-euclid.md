---
title: "扩展欧几里得算法"
date: 2026-12-06
draft: false
tags: ["扩展欧几里得", "模逆元", "数论", "笔记"]
categories: ["手搓数学定理"]
math: true
ShowToc: false
summary: "自己写一遍 gcdext：一路除到 b=0，再一层层把系数反推回来。顺手把模逆元也搓了。"
---

## 代码（替代 `gmpy2.gcdext`）

```python
def extended_Euclid_calculation(a, b):
    if b == 0:
        return a, 1, 0
    g, x, y = extended_Euclid_calculation(b, a % b)
    return g, y, x - (a // b) * y
```

## 原理

这里是用了扩展欧几里得的**回代法**。

先往下一直算，算到新的 $b$ 等于零以后就可以返回出正确的 gcd（最大公约数），然后再一层一层反推回去即可。

## 补充：求模逆元（替代 `gmpy2.invert`）

```python
def inverse(a, m):
    g, x, y = extended_Euclid_calculation(a, m)
    return x % m
```

## 原理

扩展欧几里得算法给出

$$ax + my = \gcd(a, m)$$

因为求的是逆元，所以 $\gcd(a, m) = 1$：

$$ax + my = 1$$

然后两边同时对 $m$ 取模：

$$ax \equiv 1 \pmod{m}$$

这就是逆元。

至于为什么要取余数——因为扩展欧几里得算法有可能产生负数，对 $m$ 取余数可以保证是正数。
