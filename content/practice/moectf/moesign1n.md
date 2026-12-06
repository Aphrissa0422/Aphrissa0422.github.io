---
title: "moeSign1n"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "RSA", "同态", "pwntools", "Writeup"]
categories: ["Moectf"]
math: true
ShowToc: false
summary: "网站交互题：只检查明文、不检查密文来源，用乘法同态绕过检查。"
---

## 题目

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

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

## 思路

题目运行以后是一个网站，所以是网站交互题目。

观察题目代码，我们可以知道这网站的功能：

输入 1 后输入 hex，网站帮你加密；

输入 2 后输入十进制数字，网站帮你解密，但是解密出来如果 bytes 不是 `b'MoeCTF 2026'`，那就会 incorrect。

但是如果就把这个 bytes 的 hex 数据输入到网站里面，他就会 no cheat。

观察上面的代码，它用的是 RSA 的加密方式，这个时候就可以用 RSA 的乘法同态来骗过程序，直接得出答案。

（乘法同态的原理见 [RSA 乘法同态](/notes/rsa/rsa-homomorphic/)，脚本部分见 [pwntools 入门笔记](/notes/python-tools/pwntools-note/)。）

## exp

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

封装函数太好用了。

</details>
