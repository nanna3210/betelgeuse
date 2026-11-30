---
notion_page_id: 3f5db6aa-17a8-8123-a9aa-fc6227d4a2c7
---
Absolutely. For a **Java interview**, especially with your ~5 years of experience, you should know Streams beyond basic `filter()` and `map()`.

Here is a **high-priority Java Stream API interview question list**, ordered roughly from **must-know → advanced**.

# 🔥 Java Streams Interview Questions

## 1. Core Stream Concepts — MUST KNOW

1. What is a Stream in Java?
    
2. What is the difference between a **Stream and a Collection**?
    
3. What is the difference between a **Stream and an Iterator**?
    
4. Why were Streams introduced in Java 8?
    
5. What are the main characteristics of Streams?
    
6. Is a Stream a data structure?
    
7. Does a Stream modify the original Collection?
    
8. Can a Stream be reused?
    
9. What happens if you try to reuse a Stream?
    
10. What is **lazy evaluation** in Streams?
    
11. What are **intermediate operations**?
    
12. What are **terminal operations**?
    
13. Give examples of intermediate and terminal operations.
    
14. Why does an intermediate operation not execute immediately?
    
15. When does a Stream actually start processing data?
    

---

# 2. `filter()`, `map()`, `flatMap()` — VERY IMPORTANT

16. Explain `filter()`.
    
17. Explain `map()`.
    
18. Difference between `map()` and `filter()`.
    
19. Difference between `map()` and `flatMap()`.
    
20. When would you use `flatMap()`?
    
21. How do you convert:
    

```java
List<List<Integer>>
```

into:

```java
List<Integer>
```

using Streams?

22. How do you extract employee names from a list of employees?
    
23. How do you filter employees whose salary is greater than 50,000?
    
24. How do you transform a `List<Employee>` into `List<String>`?
    
25. How do you flatten nested collections using `flatMap()`?
    

### Example interview question

```java
List<List<Integer>> numbers = List.of(
    List.of(1, 2, 3),
    List.of(4, 5),
    List.of(6, 7)
);
```

Convert it to:

```java
[1, 2, 3, 4, 5, 6, 7]
```

---

# 3. `sorted()`, `distinct()`, `limit()`, `skip()`

26. How does `sorted()` work?
    
27. How do you sort integers in ascending order?
    
28. How do you sort integers in descending order?
    
29. How do you sort employees based on salary?
    
30. How do you sort employees based on multiple fields?
    
31. What does `distinct()` do?
    
32. How does `distinct()` determine duplicates for objects?
    
33. What is the role of `equals()` and `hashCode()` with `distinct()`?
    
34. What does `limit()` do?
    
35. What does `skip()` do?
    
36. How would you find the second-highest salary using Streams?
    
37. How would you find the top 3 highest-paid employees?
    

---

# 4. `reduce()` — VERY IMPORTANT

38. What is `reduce()`?
    
39. Difference between `reduce()` and `collect()`.
    
40. How do you calculate the sum using `reduce()`?
    
41. How do you find the maximum using `reduce()`?
    
42. How do you find the minimum using `reduce()`?
    
43. What is an **identity value** in `reduce()`?
    
44. Explain:
    

```java
reduce(0, Integer::sum)
```

45. What is the difference between:
    

```java
reduce(BinaryOperator<T>)
```

and

```java
reduce(identity, BinaryOperator<T>)
```

46. Why can an incorrect identity value produce incorrect results?
    
47. How does `reduce()` work with parallel streams?
    

---

# 5. `collect()` — 🔥🔥 EXTREMELY IMPORTANT

48. What is `collect()`?
    
49. Difference between `collect()` and `reduce()`.
    
50. What is the `Collectors` class?
    
51. How does `Collectors.toList()` work?
    
52. How do you convert a Stream into a Set?
    
53. How do you convert a Stream into a Map?
    
54. What happens if duplicate keys occur with `Collectors.toMap()`?
    
55. How do you handle duplicate keys in `toMap()`?
    
56. Explain:
    

```java
Collectors.toMap()
```

57. What is the difference between:
    

```java
toList()
toSet()
toMap()
```

58. How do you collect a Stream into a specific collection?
    
59. How do you join Strings using `Collectors.joining()`?
    

---

# 6. `groupingBy()` — 🔥🔥🔥 TOP INTERVIEW TOPIC

60. What is `Collectors.groupingBy()`?
    
61. How do you group employees by department?
    
62. How do you count employees in each department?
    
63. How do you find the highest-paid employee in each department?
    
64. How do you find the average salary per department?
    
65. How do you find the total salary per department?
    
66. How do you group employees by department and then by gender?
    
67. Difference between `groupingBy()` and `partitioningBy()`.
    
68. Can `groupingBy()` have multiple levels of grouping?
    

### Example

Given:

```text
Employee
---------
John     IT       50000
Mike     IT       70000
David    HR       60000
Robert   HR       80000
```

Find:

```text
IT -> [John, Mike]
HR -> [David, Robert]
```

Then:

```text
IT -> 60000 average
HR -> 70000 average
```

---

# 7. `partitioningBy()` — IMPORTANT

69. What is `partitioningBy()`?
    
70. Difference between `partitioningBy()` and `groupingBy()`.
    
71. How do you divide employees into:
    

```text
salary > 50000
salary <= 50000
```

72. What type of Map does `partitioningBy()` return?
    
73. Can `partitioningBy()` use a downstream collector?
    

---

# 8. Finding Min / Max / First / Any

74. Difference between `findFirst()` and `findAny()`.
    
75. When can `findAny()` return different results?
    
76. How do you find the employee with the highest salary?
    
77. How do you find the employee with the lowest salary?
    
78. How do you find the second-highest salary?
    
79. How do you find the third-highest salary?
    
80. How do you find the longest String?
    
81. How do you find the shortest String?
    
82. What happens when `findFirst()` is called on an empty Stream?
    
83. Why does `findFirst()` return `Optional`?
    

---

# 9. `anyMatch()`, `allMatch()`, `noneMatch()`

84. What is `anyMatch()`?
    
85. What is `allMatch()`?
    
86. What is `noneMatch()`?
    
87. Difference between these three.
    
88. Do these operations short-circuit?
    
89. What happens when `anyMatch()` finds the first matching element?
    
90. How would you check whether any employee has salary > ₹1 lakh?
    
91. How would you check whether all employees belong to the IT department?
    

---

# 10. Optional + Streams — VERY IMPORTANT

92. Why does Stream API use `Optional`?
    
93. What is `Optional`?
    
94. Difference between:
    

```java
findFirst()
findAny()
```

95. How do you safely retrieve a value from `Optional`?
    
96. Difference between:
    

```java
orElse()
orElseGet()
```

97. What happens if `findFirst()` doesn't find anything?
    
98. Can a Stream contain null values?
    
99. How do you filter null values from a Stream?
    

Example:

```java
list.stream()
    .filter(Objects::nonNull)
```

---

# 11. Primitive Streams — IMPORTANT

100. What is the difference between:
    

```java
Stream<Integer>
IntStream
```

101. Why do primitive Streams exist?
    
102. Explain:
    

```java
mapToInt()
mapToLong()
mapToDouble()
```

103. How do you calculate the sum using `IntStream`?
    
104. How do you calculate the average?
    
105. What is the difference between `Stream<Integer>` and `IntStream`?
    
106. Why can primitive Streams be more efficient?
    

Example:

```java
list.stream()
    .mapToInt(Integer::intValue)
    .sum();
```

---

# 12. Parallel Streams — 🔥 IMPORTANT FOR SENIOR INTERVIEWS

107. What is a Parallel Stream?
    
108. Difference between sequential and parallel Streams.
    
109. How do you create a parallel Stream?
    
110. What does:
    

```java
parallelStream()
```

do?  
111. Can you convert a sequential Stream to parallel?  
112. What does:

```java
stream.parallel()
```

do?  
113. How does a parallel Stream execute tasks?  
114. What is the **ForkJoinPool**?  
115. Which thread pool does parallel Stream use by default?  
116. When should you use parallel Streams?  
117. When should you **not** use parallel Streams?  
118. Can parallel Streams make an application slower?  
119. Are Streams thread-safe?  
120. What problems can occur when modifying shared state inside a parallel Stream?

---

# 13. Short-Circuiting — VERY IMPORTANT

121. What is a short-circuit operation?
    
122. Which Stream operations are short-circuiting?
    
123. Explain:
    

```java
findFirst()
findAny()
anyMatch()
allMatch()
noneMatch()
limit()
```

124. Why is short-circuiting useful?
    
125. Does `filter()` short-circuit?
    
126. Does `map()` short-circuit?
    

---

# 14. Stream Pipeline

127. Explain the structure of a Stream pipeline.
    

For example:

```java
list.stream()
    .filter(...)
    .map(...)
    .sorted(...)
    .collect(...);
```

128. What happens internally when this pipeline executes?
    
129. In what order are Stream operations executed?
    
130. Are all elements passed through `filter()` first and then `map()`?
    
131. Explain **operation fusion**.
    
132. Why are intermediate operations lazy?
    
133. How does Stream avoid unnecessary processing?
    

This is a **very good 5+ year interview question**.

---

# 15. `map()` vs `flatMap()` — 🔥🔥

You should be able to answer this perfectly.

### `map()`

One input → one output.

```text
A → B
```

### `flatMap()`

One input → multiple outputs → flattened.

```text
A → [B, C]
A → [D, E]

        ↓

[B, C, D, E]
```

Interviewers frequently ask this.

---

# 16. Real-World Coding Questions — 🔥🔥🔥

These are probably more important than theoretical questions.

133. Find duplicate numbers in a List.
    
134. Find unique numbers.
    
135. Find frequency of each number.
    
136. Find frequency of each character in a String.
    
137. Find duplicate characters in a String.
    
138. Find the first non-repeated character.
    
139. Find the first repeated character.
    
140. Find the second-highest number.
    
141. Find the third-highest number.
    
142. Find the highest salary employee.
    
143. Find the second-highest salary employee.
    
144. Find the highest salary employee from each department.
    
145. Find the average salary of employees.
    
146. Find average salary by department.
    
147. Find employees whose salary is greater than the average salary.
    
148. Find employees with salary between 50,000 and 1,00,000.
    
149. Sort employees by salary.
    
150. Sort employees by department and then salary.
    
151. Find employees whose names start with `"A"`.
    
152. Find the number of employees in each department.
    
153. Find the department having the highest number of employees.
    
154. Find the highest-paid employee in each department.
    
155. Find the youngest employee.
    
156. Find the oldest employee.
    
157. Find employees joining after 2020.
    
158. Convert `List<Employee>` to `Map<id, Employee>`.
    
159. Convert `List<Employee>` to `Map<department, List<Employee>>`.
    
160. Remove duplicate employees.
    
161. Find common elements between two Lists.
    
162. Find elements present in List A but not List B.
    
163. Merge two Lists and remove duplicates.
    
164. Find the top 3 highest salaries.
    
165. Find the nth highest salary.
    

---

# 17. Advanced Stream Questions

166. What is a Collector?
    
167. How does `Collector<T,A,R>` work?
    
168. Explain the four functions of a Collector:
    

```text
supplier
accumulator
combiner
finisher
```

169. How would you create a custom Collector?
    
170. What is `Collectors.mapping()`?
    
171. What is `Collectors.filtering()`?
    
172. What is `Collectors.flatMapping()`?
    
173. What is `Collectors.counting()`?
    
174. What is `Collectors.summingInt()`?
    
175. What is `Collectors.averagingInt()`?
    
176. What is `Collectors.maxBy()`?
    
177. What is `Collectors.minBy()`?
    
178. What is `Collectors.reducing()`?
    
179. What is `Collectors.joining()`?
    
180. What is `Collectors.collectingAndThen()`?
    

---

# 18. Very Important Tricky Questions

These separate a **basic Java developer from someone who really understands Streams**.

181. Can you execute a Stream twice?
    
182. What happens here?
    

```java
Stream<Integer> stream = list.stream();

stream.count();
stream.forEach(System.out::println);
```

183. Does `filter()` modify the original List?
    
184. Does `sorted()` modify the original List?
    
185. Why does this produce no output?
    

```java
list.stream()
    .filter(x -> x > 10);
```

186. Why does adding `collect()` make it execute?
    
187. What happens if an intermediate operation throws an exception?
    
188. What happens if `null` is present in a Stream?
    
189. Can you modify the source collection while a Stream is processing?
    
190. What is a **non-interfering function**?
    
191. What is a **stateless function**?
    
192. Why should Stream lambda operations generally avoid side effects?
    
193. What is the difference between:
    

```java
stream()
parallelStream()
```

194. Is `parallelStream()` always faster?
    
195. Why can `parallelStream()` produce unexpected results with mutable variables?
    

---

# 🎯 If You Have Limited Time

For an interview, I would prioritize these **20 topics above everything else**:

|Priority|Topic|
|---|---|
|🔥🔥🔥|`map()` vs `flatMap()`|
|🔥🔥🔥|`filter()`|
|🔥🔥🔥|`map()`|
|🔥🔥🔥|`collect()`|
|🔥🔥🔥|`groupingBy()`|
|🔥🔥🔥|`toMap()`|
|🔥🔥🔥|`reduce()`|
|🔥🔥🔥|Find second-highest salary|
|🔥🔥🔥|Group employees by department|
|🔥🔥🔥|Highest salary per department|
|🔥🔥|`flatMap()`|
|🔥🔥|`findFirst()` vs `findAny()`|
|🔥🔥|`anyMatch()` / `allMatch()` / `noneMatch()`|
|🔥🔥|`Optional`|
|🔥🔥|Lazy evaluation|
|🔥🔥|Intermediate vs terminal operations|
|🔥🔥|Short-circuit operations|
|🔥🔥|Sequential vs parallel Stream|
|🔥🔥|`Stream<Integer>` vs `IntStream`|
|🔥🔥|`reduce()` vs `collect()`|

### For your level, don't stop at syntax

You should be able to explain **why** something works, not just write:

```java
employees.stream()
    .filter(...)
    .map(...)
    .collect(...);
```

A strong interviewer can easily follow that with:

> **"What happens internally when this Stream executes?"**

or

> **"Why is `flatMap()` different from `map()`?"**

or

> **"Why is `groupingBy()` better than manually creating a Map?"**

or

> **"Will this work correctly with `parallelStream()`?"**

Those are the questions I'd prepare for at the **4–5+ year Java/Spring level**.



