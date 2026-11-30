---
notion_page_id: 3f5db6aa-17a8-813e-b8a1-eb6cbe7826db
---
**Input:** originalString = "Computer Portal", 
              stringToBeInserted = "Science ", 
              index = 8
**Output:** "Computer Science Portal"


```java
  
String originalString = "GeeksGeeks";  
       String stringToBeInserted = "For";  
int index = 4;  
  
StringBuffer newString = new StringBuffer (originalString);  
newString.insert ( index + 1 , stringToBeInserted );  
  
System.out.println (newString.toString ());
```