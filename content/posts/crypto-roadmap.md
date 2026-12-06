---
title: "CTF Crypto 学习路线：从 0 到能独立打题"
date: 2026-12-06
draft: false
tags: ["学习路线", "Crypto", "入门"]
categories: ["笔记"]
math: false
summary: "Linux 要学多少、数论怎么补、RSA 该背哪些攻击——一份按优先级排的学习清单。"
---

## 零、先说结论

- **Linux 不用学深**，会登环境、看文件、跑脚本就够；
- **Crypto 的核心是数论 + 脚本能力**，工具是 SageMath / gmpy2 / pycryptodome；
- **按"触发条件"记攻击**，不要背名字。

## 一、Linux：够用的 20 条

| 场景 | 命令 |
|---|---|
| 看目录 | `ls -la` |
| 切目录 | `cd`、`pwd` |
| 看文件 | `cat`、`less`、`head`、`tail` |
| 搜索 | `grep -rn`、`find / -name "*flag*"` |
| 权限 | `chmod +x`、`sudo` |
| 进程 | `ps aux`、`kill -9` |
| 网络 | `curl`、`wget`、`nc`、`ssh`、`scp` |
| 压缩 | `unzip`、`tar -xzf` |
| 装包 | `pip install`、`apt install` |

**练手标准**：ssh 登进去 → `ls` 找文件 → `cat` 看内容 → `chmod +x` 跑脚本 → `scp` 拉回本地。

## 二、阶段 0：地基（1~2 周）

- Python：函数、`bytes` 与 `int` 互转、读写文件；
- 数论：模运算、逆元、快速幂、费马小定理、欧拉函数、CRT；
- 工具：`pip install gmpy2 pycryptodome sympy`，装好 **SageMath**。

必须熟练的内置函数：

```python
pow(a, b, m)        # 快速幂
pow(a, -1, m)       # 模逆（3.8+）
int.from_bytes / to_bytes
math.isqrt
```

## 三、阶段 1：RSA 全家桶（长期主力）

按"看到什么"选"用什么"：

| 看到什么 | 用什么 |
|---|---|
| n 很小 / 位数不标准 | 直接分解（factordb、yafu） |
| p、q 接近 | **费马分解** |
| e 很小、m 很短 | 低加密指数 / 广播攻击 |
| 同一个 m，两组 (n,e) | **共模攻击** |
| e 特别大 / d 很小 | Wiener 连分数 |
| 给了 hint、高位泄露 | Coppersmith 小根 |
| 给了 dp / dq | dp 泄露 |
| 两次加密相关 | Franklin-Reiter |

## 四、阶段 2：对称密码与哈希

- AES：ECB 字节翻转、CBC 比特翻转、padding oracle；
- 流密码：LCG 预测、MT19937 状态恢复、LFSR 线性恢复；
- 哈希：长度扩展攻击（`sha1(key || data)` 的经典漏洞）。

## 五、阶段 3：进阶

- DH / ElGamal：小群攻击、中间人；
- ECC：异常曲线、小群；
- 格：LLL、Coppersmith（高阶 RSA 必备）。

## 六、工具栈

| 工具 | 用途 |
|---|---|
| **SageMath** | 格、椭圆曲线、离散对数，Crypto 的瑞士军刀 |
| gmpy2 | 大整数、`iroot`、`invert` |
| pycryptodome | AES/RSA 现成实现 |
| pwntools | 远程交互 |
| z3 | 约束求解 |
| factordb / yafu | 快速分解 |

## 七、时间分配

```
Linux        ██                1~2 天
Python+数论  ██████            1~2 周
RSA          ██████████████    长期
对称/哈希    ██████            2~3 周
格/ECC       ███               有余力再上
```

## 八、怎么判断自己"够用了"

1. 给一组 `n, e, c`，5 分钟内判断该试哪种攻击；
2. 能独立写"分解 → 求 d → 解密 → 转明文"的脚本；
3. 看到 `hint`、`dp`、`n1/n2` 知道它们泄露了什么；
4. 远程交互题能用 pwntools 自动收发。

> 达到这四条，剩下的就是刷题量和手感了。
