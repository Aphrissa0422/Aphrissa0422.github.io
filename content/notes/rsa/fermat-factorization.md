---
title: "费马分解"
date: 2026-12-06
draft: false
tags: ["RSA", "费马分解", "笔记"]
categories: ["RSA"]
math: true
ShowToc: false
summary: "p 和 q 挨得太近的时候，n 就离某个完全平方数只差一点点——往上试几次就拆开了。"
---

## 什么时候用

题目给的出题源码里出现了 `q = nextPrime(p)`，或者没有任何提示，但常规工具死活分解不出 $n$。这时候你就要敏锐地察觉到：出题人可能偷懒了，生成的 $p$ 和 $q$ 挨得非常近！

只要距离足够小，我们就可以直接使用费马分解秒杀。

## 怎么攻击的

核心原理就是初中的平方差公式 $a^2 - b^2 = (a-b)(a+b)$。

因为 $n = pq$，如果 $p$ 和 $q$ 挨得很近，我们可以设：

$$a = \frac{p+q}{2}, \qquad b = \frac{p-q}{2}$$

代入公式展开，神奇的事情就发生了：

$$n = pq = a^2 - b^2$$

也就是说：

$$a^2 - n = b^2$$

因为 $p$ 和 $q$ 极度接近，所以它们的平均数 $a$ 非常接近 $n$ 的平方根，而差值 $b$ 极小。我们直接对 $n$ 开根号向上取整作为 $a$ 的起点，然后写个死循环不断往上试 $a$。只要 $a^2 - n$ 能完美开平方，我们就成功抓到了 $b$！进而算出

$$p = a - b,\qquad q = a + b$$

> PS：这招速度极快，如果 $p$ 和 $q$ 挨得近，通常循环跑几次就出结果了。但如果 $p$ 和 $q$ 离得远，这代码能跑到天荒地老，千万别死磕！

## Python 怎么实现的

我们的老朋友 `gmpy2` 再次发力，用 `isqrt` 求平方根，用 `iroot` 判断是否能完美开平方。代码逻辑固定，直接变成默写题了：

```python
import gmpy2
from Crypto.Util.number import long_to_bytes


def fermat_factorization(n):

    a = gmpy2.isqrt(n)
    if a * a < n:
        a += 1

    while True:
        b2 = a * a - n

        b, is_exact = gmpy2.iroot(b2, 2)

        if is_exact:
            p = a - b
            q = a + b
            return p, q

        a += 1
```

## 相关题目

- [ISCC 密码安全赛 区域赛 下午 T1](/practice/iscc/iscc/)
- [HnuCTF · RSA](/practice/hnuctf/rsa/)
