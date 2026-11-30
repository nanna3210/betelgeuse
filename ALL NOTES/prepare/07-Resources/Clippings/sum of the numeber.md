---
notion_page_id: 3f5db6aa-17a8-81dd-9a24-c26ff6f9a14d
---
```java 
int number = 123;  
int sum    = String.valueOf ( number ).chars ().map ( Character::getNumericValue ).sum ();  
System.out.println (sum);
```

```java 
int number = 123;
int sum = 0;

while (number != 0) {
    sum += number % 10; // extract the last digit
    number /= 10;       // remove the last digit
}

System.out.println("Sum of digits: " + sum);

```