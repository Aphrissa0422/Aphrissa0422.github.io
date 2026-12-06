---
title: "ISCC 密码安全赛 区域赛 下午 T1"
date: 2026-11-12
draft: false
tags: ["ISCC", "费马分解", "RSA", "Writeup"]
categories: ["ISCC公开赛"]
math: true
ShowToc: false
summary: "n 的两个因子挨得太近，费马分解一步到位——但别忘了题目要的是十进制数。"
---
## 题目

<img width="529" height="353" alt="image" src="/images/posts/nssctf-review-3.png" />

> **答案（十进制）**：`433204195324538614404053`

<details class="solution">
<summary>💡 思路与解答（点击展开）</summary>

### 思路

这题目一开始不知道怎么做，于是直接把n丢到网站上爆破看看是不是smooth number

yafu还没配置，就直接随便找了一个网站试试看

结果一看，完蛋

<img width="742" height="54" alt="image" src="/images/posts/nssctf-review-4.png" />

两个素数离这么近

费马分解走起了啊

谁还去网站上面爆破啊

### exp

```python
import gmpy2


n = 1516130949512411069481425281701662651618052751090524034315480505884815383482789928057498446121725076123523174508917063677901933636830873429144811792032403456254350562520361235888930942999607856274670897650113739014543795755669943
e = 65537
c = 837403663206745271616268382395662436098196874100257359484113648612269465396847199986967460579294950045595208626954170106872377054430938472977894616192930031271449289716401746115589813078852567728236014160554878212558505063677890

def fermat_test(n):
    a=gmpy2.isqrt(n)
    if a*a<=n:
        a+=1
    for _ in range(100000):
        b2=a*a-n
        b,is_exact=gmpy2.iroot(b2,2)
        if is_exact:
            return a+b,a-b
        a+=1
    return None,None

p,q=fermat_test(n)

if p and q:
    phi=(p-1)*(q-1)
    d=gmpy2.invert(e,phi)
    m=pow(c,d,n)
    print(m)
else:
    print("不是费马")
```

解题的时候还没看题目，在那里一直long_to_bytes().decode()，结果回头发现要提交的是十进制数

给自己看笑了

审题还是第一啊

后面再遇到这种题目的时候，就直接先尝试费马分解，再尝试可以用工具爆破的其他类型

</details>
