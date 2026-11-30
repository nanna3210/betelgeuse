---
notion_page_id: 3f5db6aa-17a8-81c1-b6a7-cc4e8e10f32f
---
```java
  
    public static void main ( String[] args ) {  
       int n = 6;  
       int arr[]=  {10, 22, 12, 3, 0, 6};  
       ArrayList<Integer> ans= printLeadersBruteForce(arr,n);  
       System.out.println (ans);  
    }    private static ArrayList< Integer> printLeadersBruteForce ( int[] arr , int n ) {  
       ArrayList < Integer > mn = new ArrayList <> ();  
       int                   length = arr.length;  
       int max = Integer.MIN_VALUE;  
       for ( int i = n-1 ; i >=0  ; i-- ) {  
          if ( arr[i]>max ){  
             max = arr[ i ];  
             mn.add ( arr[ i ] );  
          }       }       Collections.sort(mn, Collections.reverseOrder());  
       return mn;  
}}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

