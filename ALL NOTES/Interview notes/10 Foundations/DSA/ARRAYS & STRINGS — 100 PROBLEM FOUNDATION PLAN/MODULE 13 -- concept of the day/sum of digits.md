---
notion_page_id: 3f5db6aa-17a8-8127-b937-db99b95b4fbb
---
```java 
  
public static void main(String[] args) {  
    int i = sumOfNmbers ( 1234 );  
    System.out.println (i);  
}  
  
private static int sumOfNmbers ( int num ) {  
    int sum = 0;  
    while ( num != 0 ) {  
       int lastnum = num % 10;  
       sum = sum + lastnum;  
       num = num / 10;  
    }    return sum;  
    }
```