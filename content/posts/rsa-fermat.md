---
title: "费马分解：当 p 和 q 挨得太近"
date: 2026-12-06
draft: false
tags: ["RSA", "费马分解", "数论"]
categories: ["知识点"]
math: true
summary: "p、q 只差 198 的 758 位 RSA，一步就能分解——费马分解的原理、代码与适用边界。"
---

## 一、原理

任何奇合数都能写成两个平方数之差：

$$n = p \cdot q = \left(\frac{p+q}{2}\right)^2 - \left(\frac{q-p}{2}\right)^2 = a^2 - b^2$$

其中

$$a = \frac{p+q}{2},\qquad b = \frac{q-p}{2}$$

**当 p、q 很接近时，b 很小**，`a` 只比 `sqrt(n)` 大一点点。于是从 `a = ceil(sqrt(n))` 开始，逐个检查 `a² - n` 是不是完全平方即可。

{{< figure src="/images/diagram-fermat.png" align="center" caption="n = a² − b²：a 从 √n 开始增大，a² − n 一旦是完全平方，就得到 p、q" >}}

## 二、要试多少步

$$a - \sqrt n \approx \frac{(\sqrt q - \sqrt p)^2}{2} \approx \frac{(q-p)^2}{8\sqrt n}$$

| \|q − p\| | 约需步数（p 为 256 位） | 可行性 |
|---|---|---|
| 2^100 | 几步 | ✅ |
| 2^140 | 4.2 × 10⁶ | ✅ 几十秒 |
| 2^160 | 4.6 × 10¹⁸ | ❌ |
| q = 2p | 5 × 10⁷⁵ | ❌ |

**结论**：只有 `|p - q|` 远小于 p 时，费马分解才可用。

## 三、代码

```python
from math import isqrt

def fermat(n, max_steps=10**7):
    a = isqrt(n)
    if a * a < n:
        a += 1
    b2 = a * a - n
    for step in range(1, max_steps + 1):
        b = isqrt(b2)
        if b * b == b2:
            return a - b, a + b, step
        b2 += 2 * a + 1      # (a+1)² - n = a² - n + 2a + 1
        a += 1
    return None
```

**增量优化**：`a` 每加 1，`a² - n` 只需加上 `2a + 1`，不用重新做大数平方。

## 四、实例：iscc003

758 位的 `n`，先试小因子无果，直接上费马：

```
第 1 步: a^2-n = 9801, 是完全平方? True
p = 1231312693...4696989
q = 1231312693...4697187
q - p = 198
```

**一步命中**，因为 `b = 99`、`q - p = 2b = 198`。

## 五、什么时候该想到它

| 信号 | 说明 |
|---|---|
| n 的位数不是标准 2048 | 手搓题，素数常挑得很随意 |
| 试除、Pollard rho 都失败 | 说明没有小因子，可能 p、q 接近 |
| 题目提到 "next_prime" | 一个素数由另一个生成，必然相邻 |

快速判断：

```python
r = isqrt(n)
print(n - r * r, 2 * r + 1)   # 差值很小 → 可能接近平方数
```

## 六、四个坑

| 坑 | 后果 | 正确做法 |
|---|---|---|
| `a` 从 `floor(sqrt(n))` 起 | `a²-n` 为负 | 必须 `ceil` |
| 用 `math.sqrt` | 大数丢精度 | 用 `math.isqrt` |
| 判断平方用 `int(b2**0.5)` | 同样丢精度 | `b = isqrt(b2); b*b == b2` |
| 没设上限 | 卡死 | 设 `max_steps`，超了换 rho |

## 七、一点延伸

费马分解不只用于 RSA——任何"两个因子接近"的整数分解都能用。
反之，如果 `n` 是三个素数相乘，得先拆出一个小因子，再对剩下的用费马。
