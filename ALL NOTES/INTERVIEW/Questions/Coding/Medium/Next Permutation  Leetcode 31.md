---
notion_page_id: 3f5db6aa-17a8-81c0-9a5d-c87181fb3096
---
```java
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int arr[] = { 2 , 4 , 1 , 7 , 5 , 0 };  
       nextPermutation(arr);  
       System.out.println( Arrays.toString(arr));  
    }    private static void nextPermutation ( int[] nums ) {  
       int n = nums.length;  
       int index = -1;  
       for ( int i = n-2 ; i >=0  ; i-- ) {  
          if ( nums[ i ] < nums[ i + 1 ] ) {  
             index = i;  
             break;  
          }       }       if(index == -1){  
          reverseArray ( nums, 0,n-1 );  
          return;  
       }       for ( int i = n-1 ; i >=index  ; i-- ) {  
          if ( nums[i] >nums[index] ){  
             int temp = nums[ i ];  
             nums[ i ] = nums[ index ];  
             nums[ index ] = temp;  
             break;  
          }                 }  
       reverseArray ( nums, index+1, n-1 );  
          
    }  
    public static void reverseArray(int[] arr , int start, int end){  
                
while(start<end){  
          int temp = arr[start];  
          arr[ start ] = arr[ end ];  
          arr[ end ] = temp;  
          start++;  
          end--;  
       }    }    }
```

got the whole idea from striver video youtube channel take u forword 
the link is 
[Next Permutation - Intuition in Detail 🔥 | Brute to Optimal](https://www.youtube.com/watch?v=JDOXKqF60RQ)
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

