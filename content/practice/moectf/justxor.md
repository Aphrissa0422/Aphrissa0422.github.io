---
title: "JustXOR"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "XOR", "递推", "快速幂", "Writeup"]
categories: ["Moectf"]
math: true
ShowToc: false
summary: "看着像异或题，其实是数列题：迭代到 10²⁵ 会烧 CPU，构造等比数列拿通项，再用快速幂。"
---

## 题目

```python
from Crypto.Util.number import *
from secret import flag

M = 2039129633208009090414901212304234091626233923923301042398416489123719065081065776033127561876033127924471
n = 10 ** 25

a = [1]
for _ in range(n - 1):
    a.append((3 * a[-1] + 2) % M)

key = a[-1]
enc = bytes([x ^ y for x, y in zip(flag, long_to_bytes(key))])
print(enc)

# enc = b'it\x0bM\xfa-\xe3T{\xaa\x0f@\xa2\xf1@\xbd\x86e\x85\x9e\xfcp_o\x8f\xccd\x13\xceW\x13\x14\x11\x055b\xcbk\xa0'
```

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

## 思路

异或运算啊，还没学完底层机制就来一题。

不过怎么做我还是会的：就是对着这个得出来的 bytes 和原参数再异或一遍。

那么现在的问题就是如何求这个原参数，也就是 key。

一开始我直接把题目的代码放到我的代码里面，用题目原本的方法去求 key，结果计算机的风扇转的飞快，我意识到有哪里不对了。

一看：

```python
n = 10 ** 25
```

我的电脑受不了这个量级的运算，所以应该是有规律可言的。

代码里面看不懂的地方只有 `a[-1]`，就直接查了——原来是末项啊。

那么就有递推公式：

$$a_k = 3a_{k-1} + 2,\qquad a_1 = 1$$

高中重现了属于是。

这个比较好看，直接两边加一，构造等比数列：

$$a_k + 1 = 3(a_{k-1} + 1)$$

再把首项代回去确认无误后就可以计算出数列：

$$a_k + 1 = 3^{k-1} \cdot 2 \;\Longrightarrow\; a_k = 2 \cdot 3^{k-1} - 1$$

$3^n$ 可以直接用快速幂来计算，就可以得出答案代码了。

> **flag**：`moectf{a_simple_sequence_problem_for_u}`

## exp

```python
from Crypto.Util.number import *

M = 2039129633208009090414901212304234091626233923923301042398416489123719065081065776033127561876033127924471
n = 10**25

key = (2 * pow(3, n - 1, M) - 1) % M

enc = b'it\x0bM\xfa-\xe3T{\xaa\x0f@\xa2\xf1@\xbd\x86e\x85\x9e\xfcp_o\x8f\xccd\x13\xceW\x13\x14\x11\x055b\xcbk\xa0'
flag = bytes([x ^ y for x, y in zip(enc, long_to_bytes(key))])
print(flag)
```

python 的东西还是不够扎实啊……

</details>
