---
notion_page_id: 3f5db6aa-17a8-81e7-a7c2-cb12b1d54204
---
```java 
int[] inputArray = new int[] {111, 333, 555, 777, 333, 444, 555};  
    Set < Integer > set = new HashSet <> ();  
    List < Integer > list = Arrays.stream ( inputArray ).boxed ().filter ( x -> !set.add ( x ) ).toList ();  
    System.out.println (list);  
}
```