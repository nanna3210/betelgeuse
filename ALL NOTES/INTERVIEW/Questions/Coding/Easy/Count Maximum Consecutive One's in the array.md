---
notion_page_id: 3f5db6aa-17a8-815d-bf8a-e59baf66f2a0
---
```java
int[] prices = { 1 , 1 , 0 , 1 , 1 , 1 };  
       int count = 0;  
int maxCount = 0;  
for ( int i = 0 ; i < prices.length  ; i++ ) {  
  
    if(prices[i] == 1 ){  
       count++;  
    }else {  
       count = 0;  
    }    maxCount = Math.max(maxCount, count);  
    }  
System.out.println (maxCount);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

