---
title: "低加密指数广播攻击"
date: 2026-12-06
draft: false
tags: ["RSA", "广播攻击", "CRT", "低加密指数", "笔记"]
categories: ["RSA"]
math: true
ShowToc: false
summary: "同一个 e，一堆不同的 n 和 c——CRT 一合，再开个 e 次方就完事了。"
---

## 什么时候用

题目给了一堆 $n_1, n_2, n_3 \cdots$ 和一堆 $c_1, c_2, c_3 \cdots$，结果只有一个 $e$。

而且这个 $e$ 还非常小。

这个时候就可以使用低加密指数广播攻击。

## 怎么攻击的

题目给了 $c_1, c_2, c_3$，对应了 $n_1, n_2, n_3$，且给的 $e$ 为 3，那么就是

$$
\begin{aligned}
c_1 &= m^3 \bmod n_1\\
c_2 &= m^3 \bmod n_2\\
c_3 &= m^3 \bmod n_3
\end{aligned}
$$

根据 CRT，可以得到一个解

$$C = m^3 \bmod (n_1 n_2 n_3)$$

因为 $m$ 通常不是很长，那么就是说可以直接开方秒杀得到 $m$。

感觉和低加密指数攻击有得一拼啊。

但是如果说 $C$ 开不尽的话，那就要涉及到 Coppersmith 线性填充了。

此外如果说给的数的个数和 $e$ 的数值不相等的话那也是没有办法用这个方法的。

## Python 怎么实现的

我们的 python 工具库又发力了，直接给了一个神秘工具库 `sympy.ntheory.modular` 里的 `crt`。

这个玩意可以直接算出 CRT 的解。

那就直接变成默写题目了。

```python
import gmpy2
from sympy.ntheory.modular import crt
from Crypto.Util.number import long_to_bytes


def broadcast_attack(n_list, c_list, e):
    C, _ = crt(n_list, c_list)  # 不要后面那个结果n1n2n3，直接丢掉

    m, is_exact = gmpy2.iroot(int(C), e)

    if is_exact:
        print("明文是:", long_to_bytes(int(m)).decode(errors='replace'))
    else:
        print("no effect attack")
```

还算简单。
