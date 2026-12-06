---
title: "共模攻击"
date: 2026-12-06
draft: false
tags: ["RSA", "共模攻击", "扩展欧几里得", "笔记"]
categories: ["RSA"]
math: true
ShowToc: false
summary: "同一个 n、不同的 e 加密同一份明文，两个密文就能还原明文——不用分解 n。"
---

## 什么时候要共模攻击

同一个 RSA 用了同一个 $n$，不同的 $e$ 来加密得出不同的密文，就需要使用共模攻击。

## 怎么攻击

这里需要用到裴蜀定理，也就是拓展欧几里得算法来解决。

由于 $c_1, c_2$ 一般情况下是互素的，那么根据欧几里得算法，就是

$$e_1 s_1 + e_2 s_2 = \gcd(c_1, c_2) = 1$$

然后就可以代换，也就是

$$m^1 = m^{e_1 s_1 + e_2 s_2} = \left(m^{e_1}\right)^{s_1}\left(m^{e_2}\right)^{s_2} = c_1^{s_1} c_2^{s_2}$$

又是不用求 $p, q$ 的一天。

## Python 怎么实现

这里直接交给我们的 `gmpy2` 来解决。

这个算法是有一个工具的，就是 `gmpy2.gcdext`。

这里出来的是一个三个数的数组，因此需要用三个数去接收。

但是有一个点，$s_1$ 和 $s_2$ 有一个会是负的，也就是说需要有一部去求逆元。

也就有了下面这个脚本。

我把思路打在注释上面了，方便大家学习。

```python
import gmpy2
from Crypto.Util.number import long_to_bytes


def common_modulus_attack(n, e1, c1, e2, c2):
    g, s1, s2 = gmpy2.gcdext(e1, e2)

    # 检查互质
    if g != 1:
        return "no effect attack"

    # 处理负指数
    if s1 < 0:
        s1 = -s1
        c1 = gmpy2.invert(c1, n)  # 求 c1 的逆元
    if s2 < 0:
        s2 = -s2
        c2 = gmpy2.invert(c2, n)  # 求 c2 的逆元

    # 3. 计算明文 m = (c1^s1 * c2^s2) % n
    m = (pow(c1, s1, n) * pow(c2, s2, n)) % n

    # 4. 转字符串
    return long_to_bytes(int(m)).decode(errors='replace')


# print(common_modulus_attack(n, e1, c1, e2, c2))
```

## 相关题目

- [HnuCTF · RSA](/practice/hnuctf/rsa/)
