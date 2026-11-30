---
notion_page_id: 3f5db6aa-17a8-8100-9633-cddf97151e41
---
```java 



import java.util.*;

public class Main {
    public static int getLongestSubarray(int []a, long k) {
        int n = a.length; // size of the array.

        int left = 0, right = 0; // 2 pointers
        long sum = a[0];
        int maxLen = 0;
        while (right < n) {
            // if sum > k, reduce the subarray from left
            // until sum becomes less or equal to k:
            while (left <= right && sum > k) {
                sum -= a[left];
                left++;
            }

            // if sum = k, update the maxLen i.e. answer:
            if (sum == k) {
                maxLen = Math.max(maxLen, right - left + 1);
            }

            // Move forward thw right pointer:
            right++;
            if (right < n) sum += a[right];
        }

        return maxLen;
    }

    public static void main(String[] args) {
        int[] a = {2, 3, 5, 1, 9};
        long k = 10;
        int len = getLongestSubarray(a, k);
        System.out.println("The length of the longest subarray is: " + len);
    }
}


```

mine 
```java 
  
public class jPract {  
    public static void main ( String[] args ) {  
       int[] a = {2, 3, 5, 1, 9};  
       long k = 10;  
       int len = getLongestSubarray(a, k);  
       System.out.println (len);  
           }  
    private static int getLongestSubarray ( int[] a , long k ) {  
       int n = a.length;  
       int start = 0;  
  
       int maxLen = 0;  
       int sum = 0;  
       for ( int end = 0 ; end < n ; end++ ) {  
          sum = sum + a[ end ];  
          while(start<end && sum > k ){  
             sum = sum - a[ start ];  
             start++;  
          }          if(sum ==k ){  
             maxLen = Math.max ( maxLen , end - start + 1 );  
          }       }          return maxLen;  
           }  
}
```

### **Optimal Approach (Using 2 pointers)**: 

### **Approach:**

The steps are as follows:

1. First, we will take two pointers: left and right, initially pointing to the index 0.
2. The sum is set to a[0] i.e. the first element initially.
3. Now we will run a while loop until the right pointer crosses the last index i.e. n-1.
4. Inside the loop, we will do the following:
    1. We will use another while loop and it will run until the sum is lesser or equal to k.
        1. Inside this second loop, from the sum, we will subtract the element that is pointed by the left pointer and increase the left pointer by 1.
    2. After this loop gets completed, we will check if the sum is equal to k. If it is, we will compare the length of the current subarray i.e. (right-left+1) with the existing one and consider the maximum one.
    3. Then we will move forward the right pointer by 1. If the right pointer is pointing to a valid index(< n) after the increment, we will add the element i.e. a[right] to the sum.
5. Finally, we will return the maximum length.

**Intuition:** We are using two pointers i.e. left and right. The left pointer denotes the starting index of the subarray and the right pointer denotes the ending index. Now as we want the longest subarray, we will move the right pointer in a forward direction every time adding the element i.e. a[right] to the sum. But when the sum of the subarray crosses k, we will move the left pointer in the forward direction as well to shrink the size of the subarray as well as to decrease the sum. Thus, we will consider the length of the subarray whenever the sum becomes equal to k.  
The below dry run will clarify the intuition.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

