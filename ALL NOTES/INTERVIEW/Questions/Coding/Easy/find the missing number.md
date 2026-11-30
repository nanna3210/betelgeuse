---
notion_page_id: 3f5db6aa-17a8-810b-ac67-dcf7a047a749
---
```java 
int N = 9;  
int a[] = {1, 2, 4, 5, 3,6,7,9};  
int sum = ( N * ( N + 1 ) ) / 2;  
System.out.println (sum );  
int currentSum = 0;  
for ( int i = 0 ; i < a.length  ; i++ ) {  
    currentSum += a[ i ];  
}  
System.out.println (currentSum);  
int missingNumber = sum - currentSum;  
System.out.println ( sum - currentSum +" is the missing number");
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

