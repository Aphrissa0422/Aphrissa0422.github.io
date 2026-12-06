---
title: "连分数展开"
date: 2026-12-06
draft: false
tags: ["连分数", "维纳攻击", "笔记"]
categories: ["手搓数学定理"]
math: true
ShowToc: false
summary: "连分数展开 + 收敛子，维纳攻击的两块地基，自己手搓一遍。"
---

这个东西属于有库也要自己手搓的类型。

没办法，连分数还是太数学了。

希望 sagemath 能够解决这个问题。

## 代码

```python
def continued_fraction(n, d):
    cf = []
    while d:
        q = n // d
        cf.append(q)
        n, d = d, n % d
    return cf
```

先一个一个存进表里面。

然后就可以逼近了：

```python
def convergents(cf):
    n0, d0 = 0, 1
    n1, d1 = 1, 0
    for q in cf:
        n0, n1 = n1, q * n1 + n0
        d0, d1 = d1, q * d1 + d0
    yield n1, d1
```

上次[维纳攻击](/notes/rsa/wiener-attack/)的时候用到现在居然想不起来了。

还是要多多复习啊。
