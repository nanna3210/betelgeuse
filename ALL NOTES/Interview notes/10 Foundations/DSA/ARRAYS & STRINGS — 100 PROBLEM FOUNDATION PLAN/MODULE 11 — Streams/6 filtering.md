```java
  
public class NannaTest {  
    public static void main ( String[] args ) throws IOException {  
       List<String> words = Arrays.asList("cat", "elephant", "dog", "giraffe", "ant");  
       List < String > list = words.stream ().filter ( x -> x.length () > 3 ).toList ();  
       System.out.println (list);  
    }  
}
```

#### Question 3: Filter Multiples
Given: List nums = Arrays.asList(10, 15, 20, 25, 30, 35); Use filter() to get numbers divisible by both 5 and 2 (i.e., multiples of 10). Collect into a Set. Expected output: {10, 20, 30}

```java 
public class NannaTest {  
  
    public static void main ( String[] args ) throws IOException {  
       List<Integer> nums = Arrays.asList(10, 15, 20, 25, 30, 35);  
       List < Integer > list = nums.stream ().filter ( x -> x % 10 == 0 ).toList ();  
       System.out.println (list );  
    }  
}
```
