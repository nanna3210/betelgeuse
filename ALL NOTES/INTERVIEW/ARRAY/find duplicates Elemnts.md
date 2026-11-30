---
notion_page_id: 3f5db6aa-17a8-8149-aae4-fe7270ae21d5
---
```java 
int[] inputArray = new int[] {111, 333, 555, 777, 333, 444, 555};  
    Set < Integer > set = new HashSet <> ();  
    List < Integer > list = Arrays.stream ( inputArray ).boxed ().filter ( x -> !set.add ( x ) ).toList ();  
    System.out.println (list);  
}
```