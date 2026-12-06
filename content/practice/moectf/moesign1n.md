---
title: "moeSign1n"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "RSA", "同态", "pwntools", "Writeup"]
categories: ["Moectf"]
math: true
ShowToc: false
summary: "服务端只认 b'MoeCTF 2026'，又禁止直接加密它。用 RSA 乘法同态把明文拆成 2 和 M/2，分别加密再相乘，一次绕过检查。"
---

## 一、题目

```python
from Crypto.Util.number import *
from random import randint

flag = b'moectf{???}'
p = getPrime(512)
q = getPrime(512)
n = p * q
phi = (p - 1) * (q - 1)
while 1:
    e = randint(2, n)
    if GCD(e, phi) == 1:
        d = pow(e, -1, phi)
        break

menu = '''1. get ciphertext.
2. submit.
3. quit.'''

while 1:
    print(menu)
    choice = int(input())
    if choice == 1:
        m = bytes.fromhex(input("what message(hex form) do u want to encrtpt?\n"))
        if m == b'MoeCTF 2026':
            print('no cheat!')
            continue
        print(pow(bytes_to_long(m), e, n))
    elif choice == 2:
        enc = int(input("plz sumbit the ciphertext.\n"))
        dec = long_to_bytes(pow(enc, d, n))
        if dec == b'MoeCTF 2026':
            print("Welcome to MoeCTF 2026!")
            print(flag)
            exit()
        else:
            print("incorrect!")
    elif choice == 3:
        print("bye!")
        exit()
    else:
        print("invalid input!")
        continue
```


> **flag**：`moectf{0p3n_4_d00r_70_7h3_w0r1d_0f_m0d3rn_cryp706r4phy}`

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

## 二、思路

题目跑起来是个网站，所以这是**网站交互题**。

看代码能理清它的功能：

| 选项 | 行为 |
|---|---|
| 1 | 输入 hex，返回它的密文 |
| 2 | 输入十进制密文，解密并检查 |
| 3 | 退出 |

关键在选项 2：**解密结果必须正好等于 `b'MoeCTF 2026'`** 才会打印 flag，否则输出 `incorrect!`。

而选项 1 里有一道检查：

```python
if m == b'MoeCTF 2026':
    print('no cheat!')
    continue
```

直接把它加密会被拦下来。

但它只检查"这一次加密的明文"，**并不检查密文是怎么来的**——于是可以用 RSA 的乘法同态绕过去。

原理见 [RSA 乘法同态](/notes/rsa/rsa-homomorphic/)：两个密文相乘，解密出来就是两个明文的乘积。

## 三、这题的特殊之处：没给 n

一般的同态套路是"生成一个素数 $r$，求 $r^{-1} \bmod n$，用 $r$ 和 $r^{-1}M$ 去包装"。但这里**没给 $n$**，没法求逆元。

不过有个更简单的办法：

$$M = \text{bytes\_to\_long}(b'MoeCTF 2026')$$

这个数一定是**偶数**，那就直接拆成：

$$A = 2,\qquad B = M / 2$$

分别加密 $A$ 和 $B$，得到 $c_A$、$c_B$，提交：

$$c_A \cdot c_B \bmod n \;\Longrightarrow\; \text{解密得到 } A \cdot B = M$$

服务端看到的两次加密明文都**不是** `b'MoeCTF 2026'`，检查自然通过。

## 四、pwntools 写脚本

一开始我想手动 `nc`，结果一加密完就断线——**每次连接 `n, e, d` 都重新生成**，断开重连等于白干。所以必须在一个连接里把整套流程走完。

`from pwn import *` 之后，先设日志等级：

```python
context.log_level = "info"     # 坏了就换 "debug"，能看见每个字节
```

再用 `remote(HOST, PORT)` 连上去，靠 `recvuntil()` 等菜单、`sendline()` 发数据、`recvline()` 收结果。细节都记在 [pwntools 入门笔记](/notes/python-tools/pwntools-note/) 里了。

## 五、exp

```python
from pwn import *
from Crypto.Util.number import bytes_to_long, long_to_bytes

context.log_level = "info"

HOST, PORT = "127.0.0.1", 58104

TARGET = b"MoeCTF 2026"
M = bytes_to_long(TARGET)

io = remote(HOST, PORT)


def get_cipher(m_bytes: bytes) -> int:
    """让服务端加密一段字节，返回密文"""
    io.recvuntil(b"3. quit.")
    io.sendline(b"1")
    io.recvuntil(b"?")
    io.sendline(m_bytes.hex().encode())
    while True:
        line = io.recvline().strip()
        if line.isdigit():
            return int(line)


A = 2
B = M // A
print(f"A = {A}  B = {B}  A*B == M : {A * B == M}")

cA = get_cipher(long_to_bytes(A))
cB = get_cipher(long_to_bytes(B))
print("cA =", cA)
print("cB =", cB)

io.recvuntil(b"3. quit.")
io.sendline(b"2")
io.recvuntil(b"ciphertext")
io.sendline(str(cA * cB).encode())

print(io.recvall(timeout=5).decode(errors="replace"))
```

## 六、小结

| 点 | 经验 |
|---|---|
| 识别 | 题目跑起来是个菜单 → 交互题，先想能不能用同态 / 重放 |
| 突破口 | 只检查明文、不检查密文来源 → 乘法同态 |
| 没给 n | 用 2 和 M/2 拆，不需要逆元 |
| 工具 | pwntools 一条连接走完，**不能断线重连** |
| 提示 | 题目里是 `encrtpt?`（拼错了），`recvuntil` 要照抄 |

封装函数是真的好用——主流程只剩 `cA * cB` 一行。

</details>
