---
notion_page_id: 3f5db6aa-17a8-816e-bdbd-e1191a5b283d
---
```java
  
public class jPract {  
    public static void main ( String[] args ) {  
       int[] a = {2, 3, 5, 1, 9};  
       long k = 10;  
       int len = getLongestSubarray(a, k);  
       System.out.println (len);  
           }  
    private static int getLongestSubarray ( int[] a , long k ) {  
       int n = a.length; // size of the array.  
       Map <Integer, Integer> preSumMap = new HashMap <> ();  
       int   sum  = 0;  
       int maxLen = 0;  
       for (int i = 0; i < n; i++) {  
          //calculate the prefix sum till index i:  
          sum += a[i];  
          // if the sum = k, update the maxLen:  
          if (sum == k) {  
             maxLen = Math.max(maxLen, i + 1);  
          }          // calculate the sum of remaining part i.e. x-k:  
          int rem = ( int ) (sum - k);  
          //Calculate the length and update maxLen:  
          if (preSumMap.containsKey(rem)) {  
             int len = i - preSumMap.get(rem);  
             maxLen = Math.max(maxLen, len);  
          }          //Finally, update the map checking the conditions:  
          if (!preSumMap.containsKey(sum)) {  
             preSumMap.put(sum, i);  
          }       }       return maxLen;  
           }  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

