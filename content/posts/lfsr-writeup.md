---
title: "LFSR 流密码：用 1000 个零字节还原整份 Word"
date: 2026-12-06
draft: false
tags: ["流密码", "LFSR", "Writeup", "线性代数"]
categories: ["Writeup"]
math: true
summary: "明文里有一段全 0，密文就等于密钥流——然后解一个 64 元线性方程组，把整份文档还原出来。"
---

## 一、题目给了什么

一份 `crypt.py`：

```python
def generate_initial_state(password):
    state = b''
    for i in range(1, 5):
        state += hashlib.md5(bytes([i]) + password.encode()).digest()
    return state          # 64 字节 = 512 bit

def lfsr_step(state):
    output = state[0]
    feedback = state[0] ^ state[2] ^ state[3] ^ state[63]
    new_state = bytearray(64)
    for i in range(63):
        new_state[i] = state[i + 1]
    new_state[63] = feedback
    return output, bytes(new_state)

def encrypt_data(data, password):
    state = generate_initial_state(password)
    keystream = generate_keystream(state, len(data))
    return bytes(a ^ b for a, b in zip(data, keystream))
```

还有一个 `c.enc`，以及提示：**明文第 1700 字节起，有 1000 个字节全是 0**。

## 二、突破口：明文全 0 ⇒ 密文就是密钥流

异或的性质：

$$C_i = P_i \oplus K_i,\qquad P_i = 0 \Rightarrow C_i = K_i$$

所以 `c.enc[1700:2700]` **就是 1000 字节密钥流**（8000 个 bit），远远超过恢复 512 bit 状态所需。

## 三、LFSR 是线性的

反馈函数是异或：

$$s'_i = s_{i+1},\qquad s'_{63} = s_0 \oplus s_2 \oplus s_3 \oplus s_{63}$$

输出是 `s[0]`。**每一步都是 GF(2) 上的线性变换**，所以第 $t$ 个输出 bit 是初始 64 个 bit 的线性组合：

$$k_t = \sum_{i=0}^{63} a_{t,i}\, x_i \pmod 2$$

8000 个方程、64 个未知数——超定但相容，解一个线性方程组即可。

{{< figure src="/images/diagram-lfsr.png" align="center" caption="LFSR 结构：输出 s0，整体左移，反馈 = s0 ⊕ s2 ⊕ s3 ⊕ s63" >}}

## 四、求解代码

```python
def step(state):
    fb = state[0] ^ state[2] ^ state[3] ^ state[63]
    return state[0], state[1:] + [fb]

def keystream(state, n):
    out = []
    for _ in range(n):
        b, state = step(state)
        out.append(b)
    return out

# 用单位向量构造矩阵：第 i 列 = 初态只有第 i 位为 1 时的输出序列
M = []
for i in range(64):
    s = [0] * 64
    s[i] = 1
    M.append(keystream(s, 64))

# GF(2) 高斯消元（每行一个位掩码）
def solve_gf2(cols, k):
    rows = []
    for t in range(64):
        mask = 0
        for i in range(64):
            if cols[i][t]:
                mask |= 1 << i
        rows.append([mask, (k >> t) & 1])

    pivot = 0
    where = [-1] * 64
    for bit in range(64):
        sel = -1
        for r in range(pivot, 64):
            if (rows[r][0] >> bit) & 1:
                sel = r
                break
        if sel == -1:
            return None
        rows[pivot], rows[sel] = rows[sel], rows[pivot]
        for r in range(64):
            if r != pivot and ((rows[r][0] >> bit) & 1):
                rows[r][0] ^= rows[pivot][0]
                rows[r][1] ^= rows[pivot][1]
        where[bit] = pivot
        pivot += 1

    x = 0
    for bit in range(64):
        if where[bit] != -1 and rows[where[bit]][1]:
            x |= 1 << bit
    return x
```

## 五、还原与解密

```python
ks = c[1700:2700]
bits = [(b >> i) & 1 for b in ks for i in range(8)]   # 注意 bit 序

x = solve_gf2(M, int("".join(map(str, bits[:64])), 2))
state = [(x >> (63 - i)) & 1 for i in range(64)]      # 还原成 64 bit 状态

# 从任意位置起生成密钥流并解密
plain = bytes(a ^ b for a, b in zip(c, gen_from(state, len(c))))
open("restored.docx", "wb").write(plain)
```

打开还原出的 docx，flag 就在里面。

## 六、几个坑

| 坑 | 说明 |
|---|---|
| **bit 序** | 一个字节里是 MSB 还是 LSB 先输出，错了整列都对不上 |
| **状态对齐** | 1700 是**字节**偏移，换算成 bit 要 ×8 |
| 超定方程 | 用前 64 个方程解，剩下的用来验证 |
| 无解 | 说明 bit 序或反馈函数抄错了 |

## 七、小结

这类题的核心不是“猜密码”，而是：

1. **找到已知明文**（全 0、文件头 `PK\x03\x04`、固定格式）；
2. **把密钥流转成线性方程组**；
3. **解方程 → 恢复状态 → 生成整段密钥流**。

> 流密码的“状态”一旦泄露 64 bit，整条密钥流就全暴露了——这就是为什么真实场景要用非线性组件（如 AES-CTR）。
