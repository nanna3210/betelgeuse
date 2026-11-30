---
notion_page_id: 3f5db6aa-17a8-8143-a856-e5d52b20956b
---

1 - first find the largest 
2 - second largest : -- check each number is the number is not equal  to largest and take a new variable secondLargest and update the value if it is ,maximum ...  

```java
  
public static void main ( String[] args ) {  
    int[] nanna = { 12 , 334 , 56 , 57 , 78 , 0 , 898 };  
    int largest = nanna[ 0 ];  
    for ( int i = 0 ; i <nanna.length  ; i++ ) {  
       if(nanna[i] > largest){  
          largest = nanna[ i ];  
                 }  
    }    System.out.println (largest);  
    int secondLargest = -1123123;  
    for ( int i = 0 ; i <nanna.length  ; i++ ) {  
       if(nanna[i] != largest  && nanna[i] >secondLargest){  
          secondLargest = nanna[ i ];  
       }           }  
    System.out.println (secondLargest);
```

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

