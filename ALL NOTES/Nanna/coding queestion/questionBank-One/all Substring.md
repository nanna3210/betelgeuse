---
notion_page_id: 3f5db6aa-17a8-8131-9c60-e8e3ab17bf0f
---
```java
String str = "hello";  
for ( int i = 0 ; i < str.length () ; i++ ) {  
    for ( int j = i+1 ; j < str.length () ; j++ ) {  
       System.out.println (str.substring ( i,j ));  
    }  
}
```