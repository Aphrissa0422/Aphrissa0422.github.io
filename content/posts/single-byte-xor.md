---
title: "单字节异或：256 种可能，一分钟破完"
date: 2026-12-06
draft: false
tags: ["异或", "流密码", "Crypto"]
categories: ["知识点"]
math: true
summary: "ciphertext = [x ^ key for x in flag]，key 只有 256 种——附带爆破脚本与打分思路。"
---

## 一、什么是单字节异或

```python
flag = b"moectf{...}"
key = 64
ciphertext = [x ^ key for x in flag]
```

`for x in flag` 取到的是每个字节的 ASCII 值，全部和同一个 `key`（0~255）异或。

- **长度不变**，没有分组、没有填充；
- **加密和解密是同一个操作**：`a ^ b ^ b = a`；
- **密钥空间只有 256**。

## 二、为什么能破

$$C_i = P_i \oplus K \;\Longrightarrow\; P_i = C_i \oplus K$$

把 K 从 0 到 255 全试一遍，看哪个能解出"像话"的文本。

```
密文hex : 37353f392e3c21226a28056b29053f6e292305686a686c27

key=0x5f ( 95)  b'hj`fqc~}5wZ4vZ`1v|Z7573x'
key=0x5b ( 91)  b'lndbugzy1s^0r^d5rx^3137|'
key=0x5a ( 90)  b'moectf{x0r_1s_e4sy_2026}'   ← 就是它
key=0x59 ( 89)  b'nlf`wex{3q\2p\f7pz\1315~'
```

**注意**：256 个候选里有好几个"全可打印"，光看"能不能打印"选不出来，得看哪个像人话。

## 三、脚本

```python
ciphertext = [45, 47, 37, 35, 52, 38, 59, 36, 40, 31, 48, 50, 41, 54, 33, 52,
              37, 31, 43, 37, 57, 31, 51, 40, 47, 53, 44, 36, 31, 51, 52, 33,
              57, 31, 51, 37, 35, 50, 37, 52, 61]

for key in range(256):
    text = bytes(c ^ key for c in ciphertext)
    try:
        s = text.decode()
    except UnicodeDecodeError:
        continue
    if s.startswith("moectf{"):
        print(key, s)
```

## 四、不知道格式时怎么打分

| 判据 | 说明 |
|---|---|
| 可打印字符比例 | 低于 90% 直接淘汰 |
| 高频字母 `e t a o i n` | 英文文本的基本盘 |
| 是否含 `{ } _ flag` | CTF 特征 |
| 空格比例 | 英文里空格最常见 |

更稳的是**卡方检验**（按英文字母频率表打分），代码略长但效果好。

## 五、已知前缀时一步定 key

```python
key = ct[0] ^ ord('m')      # 45 ^ 109 = 64
```

**一个字节就定死了**，剩下的全是验证。这是最可靠的办法。

## 六、这种题的升级版

| 升级 | 特征 | 打法 |
|---|---|---|
| 多字节密钥 | 密钥重复，如 `KEY!KEY!` | 先猜长度（汉明距离），再按位置分组退化成单字节 |
| LFSR/LCG 生成密钥流 | 每次不同 | 恢复生成器状态 |
| 明文有全 0 片段 | 密文即密钥流 | 直接读出密钥流 |
| 密钥 > 255 | `key` 很大 | 实际只取低 8 位，仍等价 |

## 七、识别信号

看到下面这些，先试单字节异或：

- 密文是 `[int, int, ...]` 或一串 hex；
- **长度 = 明文长度**；
- 没有 IV、没有 nonce、没有分组对齐。

> 一句话：`x ^ key` 这种写法，key 只有 256 种，**爆破 + 挑最像人话的那个**就完了。真正要练的是打分函数，不是写循环。
