---
notion_page_id: 3f5db6aa-17a8-817e-82e3-c02196548b9e
---
```java
package org.example.jpractice;  
  
  
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] arr = {10, 20, 30, 40, 50, 60, 70};  
       int target = 50;  
       int left = 0;  
       int right = arr.length - 1;  
       while (left<=right  ){  
          int mid = left + (right - left) / 2;  
          if(arr[mid]  == target){  
             System.out.println (arr[mid]);  
             return;  
          }  
          if ( arr[mid] >target ){  
             right = mid - 1;  
          }  
          else {  
             left = mid + 1;  
          }  
       }  
       System.out.println("Element not found.");  
    }  
    }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

