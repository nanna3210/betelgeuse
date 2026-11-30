---
notion_page_id: 3f5db6aa-17a8-8186-841c-e0a5208305ab
---
This is a very common optimization when you know the characters are only lowercase English letters (`a` to `z`).

## Using HashSet

```java
Set<Character> set = new HashSet<>();

for(char c : s.toCharArray()){
    set.add(c);
}

if(set.contains('c')){
    System.out.println("Present");
}
```

### What happens internally?

If `s = "apple"`

```
set = {a, p, l, e}
```

To check:

```java
set.contains('c')
```

Java calculates hash values and searches in the hash table.

---

## Using boolean array

Since there are only 26 lowercase letters:

```
a b c d e ... z
0 1 2 3 4 ... 25
```

We can directly use an array of size 26.

```java
boolean[] seen = new boolean[26];
```

Initially:

```
Index :  0    1    2    3    4 ... 25
Letter:  a    b    c    d    e ... z

Value : false false false false false ... false
```

---

## Example

```java
String s = "apple";
```

### Iteration 1

```java
char c = 'a';

seen[c - 'a'] = true;
```

Calculation:

```java
'a' - 'a'
```

ASCII values:

```
'a' = 97
'a' = 97
```

So:

```java
97 - 97 = 0
```

Therefore:

```java
seen[0] = true;
```

Array becomes:

```
[a=true, b=false, c=false, ...]
```

---

### Iteration 2

```java
c = 'p';
```

Calculation:

```java
'p' - 'a'
```

ASCII:

```
'p' = 112
'a' = 97
```

So:

```java
112 - 97 = 15
```

```java
seen[15] = true;
```

---

### Iteration 3

```java
c = 'l';
```

```
'l' - 'a'
= 108 - 97
= 11
```

```java
seen[11] = true;
```

---

### Final array

```
Index  Letter  Value
0      a       true
1      b       false
2      c       false
3      d       false
4      e       true
...
11     l       true
...
15     p       true
```

---

## Checking existence

```java
if(seen['c' - 'a'])
```

First:

```java
'c' - 'a'
```

```
99 - 97 = 2
```

So Java actually does:

```java
if(seen[2])
```

Since:

```
seen[2] = false
```

Output:

```java
Present
```

will **not** execute.

---

## Expanded version (no shorthand)

Instead of:

```java
seen[c - 'a'] = true;
```

You can write:

```java
int index = c - 'a';
seen[index] = true;
```

And instead of:

```java
if(seen['c' - 'a'])
```

write:

```java
int index = 'c' - 'a';

if(seen[index]){
    System.out.println("Present");
}
```

---

## Visual Mapping

```
Character  Index

a          0
b          1
c          2
d          3
e          4
f          5
g          6
h          7
i          8
j          9
k          10
l          11
m          12
n          13
o          14
p          15
q          16
r          17
s          18
t          19
u          20
v          21
w          22
x          23
y          24
z          25
```

### Why is it faster than HashSet?

```java
seen[c - 'a']
```

is a direct array access:

```
O(1)
```

with almost no overhead.

Whereas `HashSet` requires:

1. Creating Character objects (autoboxing)
    
2. Computing hash codes
    
3. Looking in hash buckets
    

So for problems involving only `a-z`, interviewers often prefer:

```java
boolean[] seen = new boolean[26];
```

instead of:

```java
HashSet<Character>
```

because it's simpler and more memory efficient.