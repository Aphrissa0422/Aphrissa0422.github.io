---
title: "JustXOR"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "XOR", "递推", "快速幂", "Writeup"]
categories: ["Moectf"]
math: true
ShowToc: false
summary: "看着像异或题，其实是数列题：aₖ = 3aₖ₋₁ + 2 直接迭代到 10²⁵ 会烧 CPU，构造等比数列拿通项，再用快速幂一次算完。"
---

## 题目

题目给了一段生成密钥的脚本（大意）：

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

> **flag**：`moectf{a_simple_sequence_problem_for_u}`

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

## 一、思路

异或运算啊——可还没学完底层机制就来一题。

不过怎么做我还是会的：**对着给出的 bytes 和原参数再异或一遍**就还原了。

$$P_i = C_i \oplus K_i$$

（因为 $K_i \oplus K_i = 0$。）

那么问题就变成：**怎么求出这个 key**。

## 二、别真去迭代 10²⁵ 次

一开始我把题目的代码直接搬进自己的脚本，用原本的方法去算 key：

```python
a = [1]
for _ in range(n - 1):
    a.append((3 * a[-1] + 2) % M)
```

结果计算机的风扇转得飞起，我意识到有哪里不对——一看，`n = 10**25`。

这量级的循环，电脑受不了。所以这里**一定有规律**。

代码里看不懂的地方只有 `a[-1]`，一查：是取末项。于是就有了递推式：

$$a_k = 3a_{k-1} + 2, \qquad a_1 = 1$$

## 三、构造等比数列

高中数学重现了属于是。

两边同时加 1：

$$a_k + 1 = 3(a_{k-1} + 1)$$

于是 $\{a_k + 1\}$ 是公比为 3 的等比数列：

$$a_k + 1 = 3^{k-1}(a_1 + 1) = 3^{k-1} \cdot 2$$

代回确认首项无误（$k=1$ 时 $a_1 = 2 \cdot 3^0 - 1 = 1$ ✓），得到通项：

$$\boxed{a_k = 2 \cdot 3^{k-1} - 1}$$

所以：

$$\text{key} = a_n = 2 \cdot 3^{n-1} - 1 \pmod M$$

$3^{n-1}$ 用**快速幂**算，`pow(3, n-1, M)` 一行搞定——O(log n) 次乘法，瞬间出结果。

## 四、exp

```python
from Crypto.Util.number import *

M = 2039129633208009090414901212304234091626233923923301042398416489123719065081065776033127561876033127924471
n = 10**25

key = (2 * pow(3, n - 1, M) - 1) % M

enc = b'it\x0bM\xfa-\xe3T{\xaa\x0f@\xa2\xf1@\xbd\x86e\x85\x9e\xfcp_o\x8f\xccd\x13\xceW\x13\x14\x11\x055b\xcbk\xa0'
flag = bytes([x ^ y for x, y in zip(enc, long_to_bytes(key))])
print(flag)
```

输出：

```
b'moectf{a_simple_sequence_problem_for_u}'
```

## 五、小结

| 点 | 经验 |
|---|---|
| 识别 | 密文长度 = 明文长度、逐字节异或 → 先想"能不能直接异或回去" |
| 障碍 | key 由递推生成，暴力迭代 10²⁵ 次不可行 |
| 破法 | 一阶线性递推 → 构造等比数列 → 通项公式 |
| 工具 | `pow(base, exp, mod)` 是快速幂，指数多大都不怕 |
| Python | `long_to_bytes` / `zip` / 列表推导，基础知识要扎实 |

python 的东西还是不够扎实啊……

</details>
