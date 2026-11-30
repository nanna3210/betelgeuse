---
notion_page_id: 3f5db6aa-17a8-8173-8e62-eed714dd2adc
---
```java 
	int[] nums = {0,0,1,1,1,2,2,3,3,4};  
long  count1 = Arrays.stream ( nums ).distinct ().count ();  
System.out.println (count1);

```

```java
  
public static void main ( String[] args ) {  
          
int[] nums = {0,0,1,1,1,2,2,3,3,4};  
    Set < Integer > numssEt = new HashSet <> ();  
    for ( int i = 0 ; i <nums.length  ; i++ ) {  
       numssEt.add ( nums[ i ] );  
    }    int i = 0;  
    for ( int n : numssEt ){  
       nums[ i ] = n;  
       i++;  
    }  
      for ( int j = numssEt.size () ; j <nums.length  ; j++ ) {  
       nums[ j ] = 0;  
           }  
    System.out.println (Arrays.toString ( nums ));  
    }  
    }
```

the  below give the size but it does not modify the array
```java
int[] nums = {0,0,1,1,1,2,2,3,3,4};
HashMap < Integer, Integer > freqArrays = new HashMap <> (); 
	for ( int i = 0 ; i <nums.length ; i++ ) {
		 if(freqArrays.containsKey ( nums[i] )) {
			  freqArrays.remove ( nums[ i ] ); 
			  }
	 freqArrays.put ( nums[ i ] ,0) ; 
	 } 
	 System.out.println (freqArrays.size ()); } }
```