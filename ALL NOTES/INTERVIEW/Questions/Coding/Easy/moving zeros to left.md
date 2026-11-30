---
notion_page_id: 3f5db6aa-17a8-8148-ab8c-e4d84ce9a4a6
---
```java 
    int[] nanna = { 1 , 0 , 0 , 1 , 0 , 1 , 1 , 0 , 0 };  
    int lengthOfTHeArray = nanna.length;  
    int start = 0;  
    int end = lengthOfTHeArray -1;  
      
    while(start <end) {  
        if ( nanna[start] == 1 && nanna[end] ==0 ){  
           swap ( nanna, start , end );  
        } if (nanna[start] == 0){  
          start++;  
        }  
        if (nanna[end] ==1) {  
           end --;  
        }  
    }  
      
    System.out.println (Arrays.toString ( nanna ));  
  
}  
  
private static void swap ( int[] nanna , int start , int end ) {  
    int temp = nanna[start];  
    nanna[start] = nanna[end];  
    nanna[end] = temp;  
}


```
*** moving all even to left ***
```java 
int[] nanna = { 1 , 2 ,4 , 8 , 9 , 7 , 15 , 16 , 17 };  
    int lengthOfTHeArray = nanna.length;  
    int start = 0;  
    int end = lengthOfTHeArray -1;  
      
    while(start <end) {  
        if ( nanna[start] % 2 ==1  && nanna[end] %2 ==0 ){  
           swap ( nanna, start , end );  
        } if (nanna[start] % 2 == 0){  
          start++;  
        }  
        if (nanna[end] % 2 ==1) {  
           end --;  
        }  
    }  
      
    System.out.println (Arrays.toString ( nanna ));  
  
}  
  
private static void swap ( int[] nanna , int start , int end ) {  
    int temp = nanna[start];  
    nanna[start] = nanna[end];  
    nanna[end] = temp;  
}
```

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

