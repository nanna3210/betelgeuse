---
notion_page_id: 3f5db6aa-17a8-812e-b5fe-e7e9c27bbb4e
---
```java
int n = 153;  
Function<Integer , Integer> cb = x -> {  
    char c = ( char ) x.intValue ();  
    int  numericValue = Character.getNumericValue ( c );  
    int  i = numericValue * numericValue * numericValue;  
    return i;  
};  
Optional < Integer > reduce = String.valueOf ( n ).chars ().boxed ().map ( cb ).reduce ( ( a , b ) -> a + b );  
if ( reduce.get ().intValue () == n ){  
    System.out.println ("aarmstrong" );  
}else {  
    System.out.println ("not ana armstrong ");  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

