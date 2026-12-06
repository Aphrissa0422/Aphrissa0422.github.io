---
title: "RSA 攻击速查表：看到什么，就用什么"
date: 2026-12-06
draft: false
tags: ["RSA", "速查表", "Crypto"]
categories: ["笔记"]
math: true
summary: "把 RSA 的十几种攻击按“触发条件”排成一张表，做题时先对号入座，再动手。"
---

## 一、先做三件事

拿到题目，不管三七二十一先跑这三步：

```python
print(n.bit_length())          # 1. 模数多大？
print(gcd(e, phi))             # 2. （有 p、q 时）e 和 phi 互素吗？
print(c < n)                   # 3. 密文合法吗？
```

- **位数不标准**（比如 758 位、1024 位）→ 大概率是手搓的题，先找结构漏洞；
- **e 异常**（很小、很大、等于 1、等于 3）→ 对应不同攻击；
- **有多组 (n, e, c)** → 共模、广播、Håstad。

## 二、速查表

| 看到什么 | 用什么攻击 | 一句话原理 |
|---|---|---|
| n 很小 / 能在线分解 | 直接分解 | factordb、yafu |
| **p、q 很接近** | **费马分解** | $n = a^2 - b^2$ |
| 同一个 m，两组 (n, e) | **共模攻击** | $c_1^x c_2^y = m^{xe_1+ye_2} = m$ |
| 同一个 m，多个 n，e 相同且很小 | **Håstad 广播** | CRT 后直接开 e 次方 |
| e = 3 且 m 很短 | 低加密指数 | $m^3 < n$，直接开立方 |
| e 很大 / d 很小 | **Wiener** | 连分数逼近 $e/n$ |
| 给了 dp 或 dq | dp 泄露 | $p = \gcd(a^{e \cdot dp} - a, n)$ |
| 给了 hint（高位/线性关系） | **Coppersmith** | 格约化求小根 |
| n 有多个因子 | 模不互素 | 两两 gcd |
| 两次加密相关（线性） | Franklin-Reiter | 多项式 gcd |
| 同一 m 用不同 e 加密，且 $\gcd(e_1,e_2)=1$ | 共模 | 扩展欧几里得 |
| 明文是 flag 的一部分 + 已知前缀 | Coppersmith / 短填充 | 已知高位求小根 |

## 三、几个常用模板

### 费马分解（p、q 接近）

```python
from math import isqrt

def fermat(n):
    a = isqrt(n) + (isqrt(n) ** 2 < n)
    b2 = a * a - n
    while True:
        b = isqrt(b2)
        if b * b == b2:
            return a - b, a + b
        b2 += 2 * a + 1
        a += 1
```

### 共模攻击

```python
g, x, y = gmpy2.gcdext(e1, e2)
m = pow(c1, int(x), n) * pow(pow(c2, -1, n), int(-y), n) % n
```

> ⚠️ **x 必须配给用了 e1 的那个密文**，配反了会得到乱数。

### 小指数开方

```python
m, exact = gmpy2.iroot(c, e)
if exact:
    print(long_to_bytes(int(m)))
```

## 四、判断顺序（经验）

```
1. 先看 n 能不能直接分解（小因子 / factordb / 费马）
2. 再看 e 是否异常（小 e → 开方；大 e → Wiener）
3. 再看是否有多组密文（共模 / 广播）
4. 最后看有没有 hint / dp / 高位泄露（Coppersmith）
```

## 五、别忘了这些细节

| 细节 | 说明 |
|---|---|
| `m^e < n` 才能直接开方 | 否则要先取模 |
| 开方要 `iroot`，不要 `sqrt` | 浮点会丢精度 |
| 负指数用模逆 | `pow(c2, -1, n)` |
| 明文是数字还是字符串 | 数字直接 `print(m)`，字符串才 `long_to_bytes` |
| 开方结果要验证 | `pow(m, e, n) == c` |

> 一句话：**RSA 题不是“想算法”，是“认条件”**。表对上了，代码十分钟就能写完。
