---
notion_page_id: 3f5db6aa-17a8-8105-80ca-fc077ab82d6f
---
```java
  
public boolean checkPrimeNumebr(int number){  
    long count1 = IntStream.rangeClosed ( 2 , number ).filter ( x -> number % x == 0 ).count ();  
    if ( count1  >1) {  
       return false;  
    }    return true;  
}  
  
  
public static void main ( String[] args ) {  
    NannaPractice nannaPractice = new NannaPractice ();  
    boolean       b             = nannaPractice.checkPrimeNumebr ( 37 );  
    System.out.println (b);  
}  
  
}
```
_________________________________________________________________
```java
int number = 60 ;  
boolean b  = number > 1 && IntStream.rangeClosed ( 2 , ( int ) Math.sqrt ( number ) ).noneMatch ( x -> number % x == 0 );  
       System.out.println (b);  
       if ( b ==false){  
       IntStream.rangeClosed ( 2 , ( int ) Math.sqrt ( number ) ).filter ( x -> number % x == 0 ).forEach ( System.out::println );  
       }
```