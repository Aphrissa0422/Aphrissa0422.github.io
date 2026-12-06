---
title: "决赛，下午T1"
date: 2026-12-06
draft: false
tags: ["ISCC", "RSA", "PKCS1v1.5", "伪造签名", "Writeup"]
categories: ["ISCC公开赛"]
math: true
ShowToc: false
summary: "RSA e=3 的 PKCS#1 v1.5 验签，没校验填充串是不是全 0xFF——那就有就行。手工拼一个合法编码，开三次方，向上取整当签名。"
---

## 题目

某系统使用 RSA（公钥指数 `e = 3`）对登录命令签名。服务端校验：签名解出的消息等于目标登录命令 `CMD=LOGIN&USER=Admin&role=admin` 的 PKCS#1 v1.5 编码即视为合法，允许登录。

以下为服务端验签源码（明文公开，请仔细分析其漏洞）：

```python
def verify(signature, n, e, target):
    # ---- 步骤1：用公钥解出 EM = signature^e mod n ----
    keylen = (n.bit_length() + 7) // 8
    em = pow(signature, e, n)
    em_bytes = em.to_bytes(keylen, 'big')

    # ---- 步骤2：校验 PKCS#1 v1.5 格式 ----
    # 2a) 开头必须是 0x00 0x01（块类型 01，用于签名）
    if em_bytes[:2] != b'\x00\x01':
        return False

    # 2b) 定位 0x00 分隔符，其后应为 DigestInfo
    asn1 = sha256_der(target)             # DER 编码的目标消息摘要
    idx = em_bytes.find(b'\x00' + asn1)   # 找 "00 || DigestInfo"
    if idx < 2:                            # 分隔符必须在开头标记之后
        return False

    # ---- 2c) 返回结果 ----
    return True
```

### 参数

```python
n = 0xb9c124ca89a2bc8a79db015a46c5e30bd5f3914a41e15be5db7b45185659800382bb6ff315593a9efddcf44acd01518969b82ebae0aa42f47e53a1e81ae6bea5d1a90ffa62624d34fd165bf70626cde750e6fa9c2fc3d0042718fb003c739c407d9144f6ec2ea05479bd83983331bb996a84e6c786fb4c53dcaf2717cd93316539402b72e288b33f37fb24a8b3c2b4f7513875add5ba17eb8895981fd7906a4eb314051cd671bed6b5fac37bb6de418cc14afc218e9b46264d7bbe503e3608ed920976cdad49580b88a4a39104f1937b571dde51d9b3e0a78c3ee7066fc02311dcf0a4ae79e3b81be9f237d88769afb905fc482dcb5647aa2276038da0166fad
e = 3
target = b"CMD=LOGIN&USER=Admin&role=admin"

# target 的 SHA-256 摘要（DER 编码的 DigestInfo）
asn1 = bytes.fromhex(
    "3031300d060960864801650304020105000420"
    "04adac79091c50730eafe973208ee267087b30abacbd5c58abdd77f1f808990d"
)
```

**说明**：标准 PKCS#1 v1.5 中，`2a` 标记与分隔符 `0x00` 之间的"填充串 PS"应为 `0xFF...FF`，但本实现并未对该填充串做任何校验（是否为 `0xFF`、长度是否足够）。

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

## 一、思路

其实一开始是没有看懂的。

小明文是什么东西我当然知道，但是这个代码就是非常陌生——第一个函数就有点看不懂。

再看看提示：它说中间没有验证 `0xFF` 字节，也不验证长度。

所以就是……**有就行**？

算了，先让 AI 辅助读题目吧。经历了一系列调整以后，我终于能搞懂题目在干嘛了：

就是找一找你给的数三次方以后转 byte，有没有 `b'\x00\x01\x00'` 和后面的标准哈希值（ASN.1 前缀 + 哈希）。

所以就是单纯的**构造假签名**就行。

但是有一个问题：你构造出来的签名可能字节不够，系统会直接给你在前面添加一堆的 `\x00`。

所以为了避免这种情况，我们必须在后面补 0。

开完三次方以后不能取整，要直接**向上取整**。

至于为什么是向上取整——因为向上取整才能保证前缀（AI 音）。算了，这个肯定和计算机知识有关系。

## 二、构造

目标编码就是三段拼起来：

```
00 || 01 || 00 || DigestInfo
```

- `00 01` 是验签代码检查的块类型；
- 第二个 `00` 是分隔符（原文的 PS 填充串被整个省掉了，反正它不查）；
- 后面接 target 的 `DigestInfo`。

拼完只有 54 字节，而模长是 256 字节，所以要在**末尾补 0** 到 256 字节。补完开三次方，向上取整就是签名。

## 三、exp

```python
import gmpy2

n = 0xb9c124ca89a2bc8a79db015a46c5e30bd5f3914a41e15be5db7b45185659800382bb6ff315593a9efddcf44acd01518969b82ebae0aa42f47e53a1e81ae6bea5d1a90ffa62624d34fd165bf70626cde750e6fa9c2fc3d0042718fb003c739c407d9144f6ec2ea05479bd83983331bb996a84e6c786fb4c53dcaf2717cd93316539402b72e288b33f37fb24a8b3c2b4f7513875add5ba17eb8895981fd7906a4eb314051cd671bed6b5fac37bb6de418cc14afc218e9b46264d7bbe503e3608ed920976cdad49580b88a4a39104f1937b571dde51d9b3e0a78c3ee7066fc02311dcf0a4ae79e3b81be9f237d88769afb905fc482dcb5647aa2276038da0166fad
e = 3
asn1 = bytes.fromhex(
    "3031300d060960864801650304020105000420"
    "04adac79091c50730eafe973208ee267087b30abacbd5c58abdd77f1f808990d"
)

key = b'\x00\x01\x00' + asn1
print(key)

keylen = (n.bit_length() + 7) // 8
zero_len = keylen - len(key)
dominate = key + b'\x00' * zero_len
dominate_number = int.from_bytes(dominate, 'big')

root, is_exact = gmpy2.iroot(dominate_number, e)
signature = int(root) if is_exact else int(root) + 1
print(signature)
print(hex(signature))
```

## 四、得到的结果

```text
b'\x00\x01\x00010\r\x06\t`\x86H\x01e\x03\x04\x02\x01\x05\x00\x04 \x04\xad\xacy\t\x1cPs\x0e\xaf\xe9s \x8e\xe2g\x08{0\xab\xac\xbd\\X\xab\xddw\xf1\xf8\x08\x99\r'
790236000203154265806088653966300596976417252401117764909051315682833883228486809072335141272945048580155629670415691362008849844324832246889867237719429909153199456356866247438619265577851302166109599960
0x2853cd73e4d3f6855ad265cf866688d02cdb3e7b4afbfd82213c301e2aec1edb16f577e81b6be513f4f2dadf2d2a50feb23a5c01198947e20eadc0b308c9da297453d89e7cfb146acef8b207e470cfad6ffe7fb8d8
```

搞定。

> 学长在公众号上面的答案是手搓的开三次方——原因是虚拟机搞不了 `gmpy2`。

</details>
