---
notion_page_id: 3f5db6aa-17a8-8147-a8c0-cc5aee32cd39
---
```java
int product = Stream.of(1, 2, 3, 4).reduce(1, (a, b) -> a * b);

```
```java
int sum = Stream.of(1, 2, 3, 4).reduce(0, Integer::sum);
// or
Optional<Integer> sumOpt = Stream.of(1, 2, 3, 4).reduce((a, b) -> a + b);

```

```java 
BinaryOperator < Integer > n = ( x , y ) -> {  
    return x + y;  
          
};  
Integer i = Stream.of ( 1 , 2 , 3 , 4 ).reduce ( n ).get ();  
System.out.println (i);
```

concatenate all String 
```java 
String result = Stream.of("nanna", "bapu", "dash")
    .reduce("", (a, b) -> a + b);

```

## 🧠 When to Use `reduce()`?

Use `reduce()` when:

- You want to **collapse a stream** into **one value**.
    
- You don't want the full intermediate collection (`collect()` would be more for that).
    
- Your logic is **associative** and can be reduced step-by-step.

```java
  
List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6);  
int           sum     = numbers.stream ().filter ( x -> x % 2 == 0 ).mapToInt ( x -> x.intValue () ).sum ();  
Integer       reduce  = numbers.stream ().filter ( x -> x % 2 == 0 ).reduce ( 0 , ( x , y ) -> x + y );  
System.out.println (sum);  
System.out.println (reduce);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

