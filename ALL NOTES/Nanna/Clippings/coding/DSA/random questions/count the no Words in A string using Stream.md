---
notion_page_id: 3f5db6aa-17a8-81ba-9c88-c80ce690aa5f
---

```java
      
    String sentence = "Count the number of words in this sentence using streams";  
    long   count1   = Arrays.stream ( sentence.trim ().split ( "\\s+" ) ).toList ().size ();  
    System.out.println (count1);  
}
```

or 
```java 
       String sentence = "Count the number of words in this sentence using streams";

        long wordCount = Arrays.stream(sentence.trim().split("\\s+"))
                .filter(word -> !word.isEmpty()) // Avoid counting empty strings
                .count();

        System.out.println("Word count: " + wordCount);
    }
```
 ________________________________________________________________________
```java
public class NannaPractice {  
    public Map <String , Integer> countWords(String sentence){  
          Map < String, Integer > wordCount = new HashMap <> ();  
          String[] words = sentence.split ( "\\s+" );  
          for ( String word :  words ){  
             wordCount.put ( word , wordCount.getOrDefault ( word , 0 ) + 1 );  
          }          return wordCount;  
    }  
          
public static void main ( String[] args ) {  
       NannaPractice nanna = new NannaPractice ();  
       Map < String, Integer > stringIntegerMap = nanna.countWords ( "java is good language and java is beautiful" );  
       System.out.println (stringIntegerMap);  
    }  
  
}

```

```java 
String sentence = "Java is powerful and Java is popular";  
LinkedHashMap < String, Long > collect =  
       Arrays.stream ( sentence.split ( "\\s+" ) ).collect ( Collectors.groupingBy ( Function.identity () ,  
             LinkedHashMap::new , Collectors.counting () ) );  
Iterator < Map.Entry < String, Long > > iterator = collect.entrySet ().iterator ();  
while(iterator.hasNext ()){  
    Map.Entry < String, Long > next = iterator.next ();  
    System.out.println ( next.getKey () + " has occured " + next.getValue ()+ " times" );  
}

```