---
notion_page_id: 3f5db6aa-17a8-81e7-a396-d6366238d766
---
```java 
int[] inputArray = new int[] {111, 333, 555, 777, 333, 444, 555};  
    Set < Integer > set = new HashSet <> ();  
    List < Integer > list = Arrays.stream ( inputArray ).boxed ().filter ( x -> !set.add ( x ) ).toList ();  
    System.out.println (list);  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

