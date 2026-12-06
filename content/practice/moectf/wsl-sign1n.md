---
title: "wsl_Sign1n"
date: 2026-12-06
draft: false
tags: ["MoeCTF", "SageMath", "WSL", "Writeup"]
categories: ["Moectf"]
math: false
ShowToc: false
summary: "签到题：把题目代码丢进 SageMath（还得是 WSL 里的 10.3+），换个行就出 flag。"
---

## 题目

```python
#!/usr/bin/env sage

from sage.all import *
from sage.env import SAGE_VERSION

import hashlib
import os
import platform
import re
import sys


def die(message):
    print("[-] " + message)
    sys.exit(1)


def parse_version(version):
    parts = [int(x) for x in re.findall(r"\d+", version)]
    return tuple((parts + [0, 0, 0])[:3])


def running_in_wsl():
    if platform.system() != "Linux":
        return False

    candidates = [
        "/proc/sys/kernel/osrelease",
        "/proc/version",
    ]
    for path in candidates:
        try:
            with open(path, "r", encoding="utf-8", errors="ignore") as f:
                text = f.read().lower()
        except OSError:
            continue
        if "microsoft" in text or "wsl" in text:
            return True
    return bool(os.environ.get("WSL_DISTRO_NAME"))


def sage_103_feature_check():
    # Sage 10.3 added PARI as an explicit LLL backend:
    #     Matrix.LLL(algorithm="pari")
    M = identity_matrix(ZZ, 4)
    try:
        R, U = M.LLL(algorithm="pari", transformation=True)
    except Exception as exc:
        die("Sage 10.3 feature check failed: Matrix.LLL(algorithm='pari') cannot run.\n    " + repr(exc))

    if U * M != R:
        die("Sage 10.3 feature check failed: LLL transformation matrix is inconsistent.")

    return R, U


if parse_version(SAGE_VERSION) < (10, 3, 0):
    die("SageMath version is {}, but this challenge needs SageMath 10.3 or newer.".format(SAGE_VERSION))

if not running_in_wsl():
    die("This script must be run inside WSL. Native Windows SageMath and web SageMath are not accepted.")

R, U = sage_103_feature_check()

try:
    from Crypto.Cipher import AES
    from Crypto.Util.Padding import unpad
except ImportError:
    die("pycryptodome is missing. Install it with: python -m pip install pycryptodome")

seed = "moectf-sage-wsl-v1|{}|{}".format(
    ",".join(str(x) for x in R.list()),
    ",".join(str(x) for x in U.list()),
)
key = hashlib.sha256(seed.encode()).digest()
iv = bytes.fromhex("536167654d61746831302e332057534c")
ciphertext = bytes.fromhex(
    "ffeae169b5e48510d012743516af6d73718e0be4a713eacb4f6011"
    "9250bfb76413c3e093309b4c5a61b0645a121ca384"
)

flag = unpad(AES.new(key, AES.MODE_CBC, iv).decrypt(ciphertext), 16).decode()
print("[+] SageMath {} detected".format(SAGE_VERSION))
print("[+] WSL detected")
print("[+] pycryptodome detected")
print(flag)
```

> **flag**：`moectf{wow_y0u_successfully_installed_it_103}`

## 思路

这个东西没什么好说的：**去 SageMath 里面把代码敲进去，换行就可以了**。

## 这题在考什么

它不是密码学题，是**环境验收题**。脚本会依次检查四件事，任何一项不过都会 `die()`：

| 检查 | 要求 | 失败提示 |
|---|---|---|
| Sage 版本 | ≥ 10.3 | `needs SageMath 10.3 or newer` |
| 运行环境 | WSL（`/proc/version` 含 microsoft/wsl，或有 `WSL_DISTRO_NAME`） | `must be run inside WSL` |
| LLL 后端 | `Matrix.LLL(algorithm="pari")` 能跑 | `Sage 10.3 feature check failed` |
| 依赖 | pycryptodome | `pycryptodome is missing` |

**为什么非要 10.3**：PARI 作为显式 LLL 后端是 10.3 才加进来的，老版本没有 `algorithm="pari"` 这个参数。
**为什么非要 WSL**：原生 Windows 的 Sage 和网页版 Sage 都被排除，考的就是"自己把环境装起来"。

## 一点补充

SageMath 不是普通 Python，直接扔进 `python xxx.py` 会报错：

```python
from sage.all import *
R = IntegerModRing(97)   # 原生 Python 没有这个
a = R(5)
a ^ 2                    # Sage 里 ^ 是幂，Python 里是异或
```

所以要么 `sage script.sage`，要么像题目这样加 shebang：`#!/usr/bin/env sage`。

## key 是怎么来的

`key` 来自单位矩阵的 LLL 结果：

```python
M = identity_matrix(ZZ, 4)
R, U = M.LLL(algorithm="pari", transformation=True)
```

单位矩阵本身就是 LLL 既约的，所以 $R = U = I$，`seed` 固定为：

```
moectf-sage-wsl-v1|1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1|1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1
```

也就是说——**只要环境判过了，跑出来一定是同一个 flag**，LLL 只是"证明你环境对"的仪式感。

> 结论：签到题，考的是"能装好 Sage + WSL"，不是密码学。
