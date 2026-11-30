---
notion_page_id: 3f5db6aa-17a8-8167-95f5-da0117684ca6
---
```java 
  
public class jPract {  
    public static void main ( String[] args ) {  
       int[] nums = { 3 , 1 , -2 , -5 , 2 , -4 };  
       int[] ints = rearrangeArray ( nums );  
       System.out.println ( Arrays.toString (ints));  
       
    }  
    
	  public static int[] rearrangeArray(int[] nums) {  
       int positiveIndex = 0;  
       int negativeIndex = 1;  
       int[] ans = new int[ nums.length ];  
       for ( int i = 0 ; i <nums.length  ; i++ ) {  
          if(nums[i] <0){  
             ans[negativeIndex]= nums[ i ];  
             negativeIndex = negativeIndex + 2;  
          }          if(nums[i]>0){  
             ans[ positiveIndex ] = nums[ i ];  
             positiveIndex += 2;  
          }       }       return ans;  
    }}
```

```JAVA
public class jPract {  
    public static void main ( String[] args ) {  
       int n = 4;  
       int A[]= {1,2,-4,-5};  
       int[]ans= RearrangebySign(A,n);  
       System.out.println (Arrays.toString ( ans ));  
    }    private static int[] RearrangebySign ( int[] a , int n ) {  
       ArrayList < Integer > pos = new ArrayList <> ();  
       ArrayList < Integer > neg = new ArrayList <> ();  
       for ( int i = 0 ; i <n  ; i++ ) {  
          if ( a[ i ] < 0 ) {  
             neg.add ( a[ i ] );  
          }          else {  
             pos.add ( a[ i ] );  
          }                      
          }  
       for ( int i = 0 ; i <n/2  ; i++ ) {  
          a[ i * 2 ] = pos.get ( i );  
          a[ i * 2  +1] = neg.get ( i );  
       }       return a;  
           }  
    }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

