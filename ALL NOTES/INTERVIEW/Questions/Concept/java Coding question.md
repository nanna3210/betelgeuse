---
notion_page_id: 3f5db6aa-17a8-81a3-93c2-f111229f3c33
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
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

