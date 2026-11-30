---
notion_page_id: 3f5db6aa-17a8-81ab-aa9f-c2731a33ffcb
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
    }  
    
    int i = 0;  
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

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

