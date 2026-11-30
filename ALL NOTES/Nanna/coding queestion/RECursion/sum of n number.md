---
notion_page_id: 3f5db6aa-17a8-8105-abd7-ffb66f131b85
---
understand
[Re 3. Parameterised and Functional Recursion | Strivers A2Z DSA Course](https://www.youtube.com/watch?v=69ZCDFy-OUo&list=PLgUwDviBIf0oF6QL8m22w1hIDC1vJ_BHz&index=10)

```java
  
public class SumOfnNumber {  
    public static void main ( String[] args ) {  
       sumOfNnumb(5, 0);  
    }    private static void sumOfNnumb (int i , int sum  ) {  
       if(i<1){  
       System.out.println (sum );  
          return;  
       }       sumOfNnumb ( i - 1 , sum + i );  
    }
}
```


functional 
```java
  
public class SumOfnNumber {  
    public static void main ( String[] args ) {  
       int i = sumOfNnumb ( 5 );  
       System.out.println (i);  
    }    private static int  sumOfNnumb (int num  ) {  
       if ( num  == 0 ) {  
          return 0;  
       }       return num + sumOfNnumb ( num - 1 );  
    }}
```