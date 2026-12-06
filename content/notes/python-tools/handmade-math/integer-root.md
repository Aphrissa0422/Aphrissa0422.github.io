---
title: "整数开根"
date: 2026-12-06
draft: false
tags: ["整数开根", "二分", "iroot", "笔记"]
categories: ["手搓数学定理"]
math: true
ShowToc: false
summary: "自己写一遍 iroot：确定上下界，二分逼近，最后返回「整数根 + 是否完全开尽」。"
---

## 代码（替代工具 `gmpy.iroot`）

实则并没有完全替换，毕竟输出的不是数字+判断。

```python
def gmpy2_iroot(x, y):
    io, hi = 1, 1 << ((x.bit_length() + y - 1) // y)
    while io < hi:
        mid = (io + hi + 1) // 2
        if mid ** y <= x:
            io = mid
        else:
            hi = mid + 1
    return io, io ** y == x
```

## 原理

这里就是使用**二分法**来计算高次方根。

2 次的话这里只要用 python 自带库 `math` 就可以。

然后这里找边界找的是下界 $1$，上界 $2^{x.\text{bit\_length}() + y - 1 \ //\ y}$。

就是移位开始发力了。

这里 `//` 运算符是向下取整，所以就是加了一个 $y-1$ 保证上界不会小。

同理，下面也一样。

然后二分法找一个符合条件的即可。
