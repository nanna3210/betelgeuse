---
notion_page_id: 3f5db6aa-17a8-8108-b3c9-db7b5d06c020
---
```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] inputArray = new int[] {111, 333, 555, 777, 333, 444, 555};  
       LinkedHashSet<Integer> dupNumber = new LinkedHashSet ();  
       for ( Integer  num: inputArray ){  
          if ( !dupNumber.add ( num  ) ){  
             System.out.println (num);  
          }  
       }  
  
  
    }  
          
}
```

```java 
int[] inputArray = new int[] {111, 333, 555, 777, 333, 444, 555};  
Set < Integer > set = new HashSet <> ();  
int[] array = Arrays.stream ( inputArray ).filter ( x -> !set.add ( x ) ).toArray ();  
System.out.println (Arrays.toString ( array ));
```

```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] inputArray = new int[]{ 111 , 333 , 555 , 777 , 333 , 444 , 555 };  
       for ( int i = 0 ; i <inputArray.length  ; i++ ) {  
          for ( int j = i+1 ; j <inputArray.length  ; j++ ) {  
             if ( inputArray[i] == inputArray[j] ){  
                System.out.println (inputArray[i]);  
             }  
          }  
       }  
             
}  
          
      
}
```

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

