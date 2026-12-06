---
title: "哈希长度扩展：sha1(key + data) 为什么危险"
date: 2026-12-06
draft: false
tags: ["哈希", "长度扩展", "Writeup"]
categories: ["知识点"]
math: true
summary: "只用签名和密钥长度，就能在不知道 key 的情况下伪造 sha1(key||data||padding||extra)。"
---

## 一、题目长什么样

```python
token = sha1(secret_key + user_data)
```

服务端校验时重新算一遍，相等就通过。已知：

- `secret_key` 长度 **12 字节**（内容未知）；
- 一组合法样本：`user_data = user=normal&role=normal`，以及它的 `token`。

目标：构造 `user_data` 让服务端认为 `role=admin`。

## 二、漏洞根源：Merkle–Damgård 结构

SHA-1 是“分块压缩”：

```
H0 = IV
H1 = compress(H0, block1)
H2 = compress(H1, block2)
...
最终 hash = Hn
```

**每一块的输出直接作为下一块的输入**。

攻击者已知 `H = sha1(key || data)`，也就是知道了 **处理完 `key||data||padding` 之后那个内部状态**。
于是可以把这个状态当作起点，**继续往后追加数据**，而不需要知道 key。

$$sha1(k \| m \| pad \| m') = f(H_{k\|m},\ m')$$

## 三、用 hashpump 一条命令

```bash
hashpump -s <原来的token> \
         -d "user=normal&role=normal" \
         -a "&role=admin" \
         -k 12
```

输出两样东西：

1. 新的签名 `new_sig`；
2. 新的 `data`（包含原来的内容 + 一段**二进制填充** + 追加内容）。

提交时把 `data` 原样（按字节）发给服务端即可。

## 四、最容易翻车的点：填充是二进制

`pad` 里含 `\x80` 和 `\x00`，直接当字符串传会坏掉。必须：

- 用 `bytes` 处理，而不是 `str`；
- 提交时做 **URL 编码**，保留原始字节：

```python
def urlencode_raw(b: bytes) -> str:
    out = []
    for byte in b:
        if 0x21 <= byte <= 0x7E and chr(byte) not in '=&%+':
            out.append(chr(byte))
        else:
            out.append(f'%{byte:02X}')
    return ''.join(out)
```

服务端如果用 `parse_qs` 解码，`%00` 会变回 `\x00`，长度和内容就对上了。

## 五、手工实现（不想装 hashpump）

SHA-1 的压缩函数是公开的，可以自己接：

1. 把 `H` 拆成 5 个 32 位字（大端）；
2. 从“已处理长度”继续填充新消息；
3. 用 `H` 作为初始状态跑压缩。

Python 里可以用 `pysha3` 之类的库，或者自己写 60 行压缩函数——**原理比代码重要**。

## 六、防御

| 做法 | 说明 |
|---|---|
| **HMAC** | `HMAC(key, msg)` 专门防长度扩展 |
| 先哈希后加密 | `sha1(data || key)`（但仍不推荐） |
| 换 SHA-3 | 海绵结构，天然免疫 |

> 一句话：**`hash(key || data)` 等于把内部状态送给了攻击者**；只要知道 key 长度，就能无限续写。
