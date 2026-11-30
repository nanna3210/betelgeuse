---
notion_page_id: 3f5db6aa-17a8-814a-ab30-e76f51d60d8f
---
```java 
int number = 23429;  
int sum = 0;  
while(number !=0){  
    int remainder = number % 10;  
    number = number / 10;  
    sum = sum + remainder;  
}  
System.out.println (sum);
```
# using Stream api 
```java
int number = 23429;  
Function<Integer, Integer> numMap  =x -> {  
    char c = ( char ) x.intValue ();  
    int  numericValue = Character.getNumericValue ( c );  
    return Integer.valueOf ( numericValue );  
};  
int sum = String.valueOf ( number ).chars ().boxed ().map ( numMap ).mapToInt ( x -> x.intValue () ).sum ();  
System.out.println (sum);
```