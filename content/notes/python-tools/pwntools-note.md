---
title: "pwntools 入门笔记"
date: 2026-12-06
draft: false
tags: ["pwntools", "Python", "工具"]
categories: ["Python工具"]
math: false
summary: "打交互题绕不开 pwntools：连上服务、等提示、发数据、收结果。记几条最常用的，再写个封装函数就够用了。"
---

## 一、为什么要用 pwntools

Crypto 里有一类题不是"给一堆数字让你算"，而是**跑起来一个服务**，让你跟它交互：

- 输入 1 → 它返回一段密文；
- 输入 2 → 它输出解密结果；
- 参数每次连接都随机，**必须在同一条连接里完成所有操作**。

手动 `nc` 很容易断线，脚本才是正解。

## 二、装好之后第一步

```python
from pwn import *

context.log_level = "info"    # 打印收发的数据
```

- `info`：能看到发了什么、收到什么，够用；
- 出问题时换成 `debug`，会打出更细的字节流。

> 注意：pwntools 发送的必须是 **bytes**，不是 str。写 `sendline("1")` 会报错，要写 `sendline(b"1")`。

## 三、最常用的六个函数

```python
io = remote(HOST, PORT)     # 连接
io.recvuntil(b"3. quit.")   # 一直读到出现这个字符串
io.sendline(b"1")           # 发送一行（自动补 \n）
io.recvline()               # 读一行
io.recvall(timeout=5)       # 读到连接结束，最多等 5 秒
io.close()                  # 关闭
```

几个细节：

| 函数 | 说明 |
|---|---|
| `recvuntil(x)` | 读到 `x` 出现为止，`x` 不会返回 |
| `recvline()` | 读一行，**保留结尾的 `\n`**，记得 `.strip()` |
| `recvall(timeout=k)` | 读到 EOF，或等满 `k` 秒；适合最后收 flag |
| `sendline(x)` | 发送并换行；`send(x)` 不换行 |

## 四、常见坑

**① 菜单没读完就发数据**

服务端是"打印菜单 → 等你输入"，所以必须先 `recvuntil(b"3. quit.")` 把菜单吃掉，再 `sendline`。

**② 一行里混着提示和数字**

比如 `what message(hex form) do u want to encrtpt?` 之后才是纯数字。用 `recvuntil(b"?")` 定位，然后循环 `recvline()` 直到拿到纯数字行：

```python
while True:
    line = io.recvline().strip()
    if line.isdigit():
        return int(line)
```

**③ 每次连接参数都变**

RSA 的 `n, e`, `d` 每次启动都重新生成，所以**不能断开重连**，所有步骤必须在同一个 `io` 里做完。

**④ 提示文字有拼写错误**

题目里写的是 `encrtpt?`（少个 y），照着代码抄的提示去 `recvuntil` 才不会卡住。

## 五、封装函数是真的好用

把"发一条消息、拿回密文"包成一个函数，主流程就只剩三行：

```python
def get_cipher(m_bytes: bytes) -> int:
    io.recvuntil(b"3. quit.")
    io.sendline(b"1")
    io.recvuntil(b"?")
    io.sendline(m_bytes.hex().encode())
    while True:
        line = io.recvline().strip()
        if line.isdigit():
            return int(line)
```

之后的逻辑就是 `c1 = get_cipher(...)`、`c2 = get_cipher(...)`、`c3 = c1 * c2`——读起来跟写数学一样。

实战例子见 [moeSign1n](/practice/moectf/moesign1n/)。
