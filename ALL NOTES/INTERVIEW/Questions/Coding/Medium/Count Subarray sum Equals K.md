---
notion_page_id: 3f5db6aa-17a8-8198-a36a-e8f6d01ae931
---
```java 

    public static void main ( String[] args ) {  
       int[] arr = { 3, 1, 2, 4 };  
       int length = arr.length;  
       int target = 6;  
       int count  = 0;  
       for ( int i = 0 ; i <length  ; i++ ) {  
          for ( int j = i ; j <length  ; j++ ) {  
             int sum = 0; // reset sum for each subarray  
             for ( int k = i ; k <= j ; k++ ) {  
  
                sum += arr[ k ];  
                             }  
             if ( sum == target ) {  
                count++;  
             }  
                    }  
       }       System.out.println ( count );  
    }}
```

also print the sub arrays 
```java 
    public static void main ( String[] args ) {  
       int[] arr = { 3, 1, 2, 4 };  
       int length = arr.length;  
       int target = 6;  
       int count  = 0;  
       for ( int i = 0 ; i <length  ; i++ ) {  
          for ( int j = i ; j <length  ; j++ ) {  
             int sum = 0; // reset sum for each subarray  
             for ( int k = i ; k <= j ; k++ ) {  
  
                sum += arr[ k ];  
                             }  
             if ( sum == target ) {  
                count++;  
                System.out.print("Subarray " + count + ": [");  
                for ( int k = 0 ; k <=j  ; k++ ) {  
                   System.out.print (arr[k]);  
                   if(k<j){  
                      System.out.print (",");  
                   }  
                                }  
                System.out.print ("]");  
                System.out.println ();  
                             }  
               
                    }  
       }       System.out.println ( "total sub array that adds  up to  " + target + "is " + count );  
    }}
```

optimal
```java
import java.util.*;

public class tUf {
    public static int findAllSubarraysWithGivenSum(int arr[], int k) {
        int n = arr.length; // size of the given array.
        Map mpp = new HashMap();
        int preSum = 0, cnt = 0;

        mpp.put(0, 1); // Setting 0 in the map.
        for (int i = 0; i < n; i++) {
            // add current element to prefix Sum:
            preSum += arr[i];

            // Calculate x-k:
            int remove = preSum - k;

            // Add the number of subarrays to be removed:
            cnt += mpp.getOrDefault(remove, 0);

            // Update the count of prefix sum
            // in the map.
            mpp.put(preSum, mpp.getOrDefault(preSum, 0) + 1);
        }
        return cnt;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 2, 4};
        int k = 6;
        int cnt = findAllSubarraysWithGivenSum(arr, k);
        System.out.println("The number of subarrays is: " + cnt);
    }
}


```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

