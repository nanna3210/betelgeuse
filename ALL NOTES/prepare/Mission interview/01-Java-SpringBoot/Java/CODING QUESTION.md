---
notion_page_id: 3f5db6aa-17a8-811f-b695-e14e50ded93a
---
*reversing String *
```java
  
//using StringBUilder  
  
StringBuilder stringBuilder = new StringBuilder(nanna);  
        StringBuilder reverse = stringBuilder.reverse();  
        System.out.println(reverse);  
  
  
//using char array   
char[] nannaChar = nanna.toCharArray();  
  
        for (int i = nannaChar.length-1; i >=0 ; i--) {  
            System.out.print(nannaChar[i]);  
        }  
  
//using collection frameWork   
  
List<Character> characterList = new ArrayList<>();  
        for (char c :nanna.toCharArray()){  
            characterList.add(c);  
        }  
        Collections.reverse(characterList);  
        StringBuilder stringBuilder = new StringBuilder();  
        for (char c: characterList){  
            stringBuilder.append(c);  
        }  
        System.out.println(stringBuilder);
```