---
notion_page_id: 3f5db6aa-17a8-8174-a660-d4fe8f4cdcde
---
```java 
public class NannaPractice {  
    public static int[] twoSum(int []   nums, int target){  
       int start = 0;  
       int end = nums .length -1 ;  
       int sum = 10;  
       while(start < end){  
          if(nums[start] + nums[end] > sum ){  
             end--;  
          }  
          else if(nums[start]+ nums[end] < sum ){  
             start++;  
          }  
          else {  
             return new int[]{ start , end };  
          }  
          start++;  
          end--;  
       }       throw new IllegalArgumentException ( "not found" );  
       }  
          
public static void main ( String[] args ) {  
       int[] nums = {3,6,5, 8, 4, 7};  
       Arrays.sort ( nums );  
       int[] ints = twoSum ( nums , 10 );  
       System.out.println (Arrays.toString ( ints ));  
    }  
       }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

