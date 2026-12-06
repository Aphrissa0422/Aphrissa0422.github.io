---
title: "维纳攻击"
date: 2026-12-06
draft: false
tags: ["RSA", "维纳攻击", "连分数", "笔记"]
categories: ["RSA"]
math: true
ShowToc: false
summary: "e 特别大、d 特别小的时候，e/n 就会非常接近 k/d。用连分数把它逼近出来，私钥就爆了。"
---

## 什么是维纳攻击

维纳攻击适用于 $e$ 较大，甚至与 $n$ 的数量级差不多的情况下使用。

## 怎么攻击

维纳攻击是在 $d$ 和 $e$ 生成中找漏洞的攻击方式。

因为 $e$ 比较大，由于 $ed \equiv 1 \pmod{\varphi(n)}$，所以 $d$ 的数值就会偏小。

由这个式子可以得到始终存在一个实数 $k$ 使得

$$ed = 1 + k\varphi(n)$$

两边同时除以 $d\varphi(n)$，就有

$$\frac{e}{\varphi(n)} = \frac{1}{d\varphi(n)} + \frac{k}{d}$$

由于在 RSA 的一般情况下 $\varphi(n)$ 接近 $n$（$\varphi(n) \approx n$），而 $\dfrac{1}{d\varphi(n)}$ 无限接近于零，

所以

$$\frac{e}{n} \approx \frac{k}{d}$$

差距真的很大。

那我们要怎么来求这个 $k$ 呢？就是需要亿点关于逼近的知识来证明了。

## 勒让德定理

这里说的是逼近领域的勒让德定理，和第一章那个求质因数的勒让德定理重名。

讲的是当

$$\left| a - \frac{p}{q} \right| < \frac{1}{2q^2}$$

时，那么 $\dfrac{p}{q}$ 就是 $a$ 连分数逼近的一个渐近分数。

我们这里已知的 $a$ 就是 $\dfrac{e}{n}$ 了。

这个定理是可以通过反证法证明的。

Weiner 证明了只要这个 $d$ 的误差在 $\dfrac{1}{3}N^{\frac{1}{4}}$ 之内，那就可以通过这个定理来进行连分数展开得到这个 $d$。

具体证明过程就是运用了一些具体定义和放缩，来进行基于这个定理的近似计算，最后化成和这个定理相似的样子：

$$\left| \frac{e}{n} - \frac{k}{d} \right| = \left| \frac{ed - kN}{Nd} \right|$$

把 $ed = 1 + k\varphi(n)$ 和 $\varphi(n) = (p-1)(q-1)$ 代入，可以得到

$$\text{原式} = \left| \frac{k(p+q-1) - 1}{Nd} \right|$$

因为 $0 < k < d$，且在 $p, q$ 的二进制长度相等的情况下假设 $p < q < 2p$，

结合 $pq = N$，就可以推出 $p + q < 3\sqrt{N}$。

于是就有

$$\left| \frac{e}{n} - \frac{k}{d} \right| = \frac{3}{\sqrt{N}}$$

然后把上面那个定理一比较，就有了 $d$ 的误差范围。

于是就可以使用连分数进行展开，爆破私钥 $d$。

## python 怎么实现

很遗憾，这次 python 非常飞舞，并没有一个能求连分数展开的函数。

所以关于这个[连分数](/notes/python-tools/handmade-math/continued-fraction/)的所有内容都要自己手搓。

维纳攻击分为以下几个步骤。

### 1. 连分数展开

```python
def continued_fraction(n, d):
    cf = []
    while d:
        q = n // d
        cf.append(q)
        n, d = d, n % d
    return cf
```

这里就是把所有展开结果全部存进表里面。

### 2. 还原成收敛子

```python
def convergents(cf):
    n0, d0 = 0, 1
    n1, d1 = 1, 0
    for q in cf:
        n0, n1 = n1, q * n1 + n0
        d0, d1 = d1, q * d1 + d0
    yield n1, d1
```

这里用的是 `yield`，来确认这里面的所有收敛子。

至于为什么上面要假设第 0 个的分子分母为 $0, 1$，第一个则分别为 $1, 0$，这个应该是可以用不定方程推出来的。

连分数的分子分母是可以分别找出来一个涉及数列三项的递推式的，但是感觉又不太像，毕竟这里面涉及的变量有点多。

后面学习到了会试着推一下。

### 3. 一个一个尝试验证

```python
def Weiners_attack(e, n):
    cf = continued_fraction(e, n)
    for k, d in convergents(cf):
        if k == 0:
            continue
        if (e * d - 1) % k != 0:
            continue
        phi = (e * d - 1) // k
        s = n - phi + 1
        delta = s * s - 4 * n
        if delta < 0:
            continue
        root, is_exact = gmpy2.iroot(delta, 2)
        if is_exact:
            p = (s - root) // 2
            q = (s + root) // 2
            if p * q == n:
                return p, q, d
    return None, None, None
```

这里经过了四重验证把关。

这个收敛逼近还是太不安全了，稍有不慎程序就死给你看，所以这里给了很多重保险：

1. `k = 0` 的话，那么就继续循环；
2. 如果这个 $k$ 不能整除 $e \cdot d - 1$，那么也继续循环；
3. 我们可以通过这个式子求出 $\varphi(n)$，然后通过这个 $\varphi(n)$ 来解出这个 $p + q$，再结合 $pq = n$ 就可以构造韦达定理。

如果这个方程的 $\delta$ 能正常开方而且两个解的乘积等于 $n$，那么就爆破成功。

这样就可以避开很多的数学巧合，来得出答案。
