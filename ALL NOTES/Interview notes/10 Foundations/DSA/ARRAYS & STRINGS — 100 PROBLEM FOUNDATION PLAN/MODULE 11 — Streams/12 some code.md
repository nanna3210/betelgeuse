---
notion_page_id: 3f5db6aa-17a8-8139-8c8e-e0059ffd5a72
---
```java
  
List<String> names = List.of("Alice", "bob", "Charlie", "diana", "Bob", "alice");  
Map < Integer, List < String > > collect = names.stream ().collect ( Collectors.groupingBy ( String::length ) );  
  
Set < Map.Entry < Integer, List < String > > > entries = collect.entrySet ();  
for ( Map.Entry < Integer, List < String > > na : entries ) {  
    System.out.println (na.getKey ()+ "  length words are  --> " + na.getValue ().stream ().collect ( Collectors.joining (" , ") ));  
}
```

```java
  
List<String> names = List.of("Alice", "bob", "Charlie", "diana", "Bob", "alice");  
LinkedHashMap < Integer, List < String > > collect = names.stream ().collect ( Collectors.groupingBy ( String::length , LinkedHashMap::new , Collectors.mapping ( String::toUpperCase , Collectors.toList () ) ) );  
System.out.println (collect);
```

```java
int[] arr = {1, 2, 2, 3, 3, 3, 4};  
Map<Integer, Long > nanna=  
       Arrays.stream ( arr ).boxed ().collect ( Collectors.groupingBy ( Function.identity () ,  
       Collectors.counting () ) );  
for ( Map.Entry < Integer, Long > a : nanna.entrySet () ) {  
    System.out.println  (a.getKey ()+ " this number has the frequency of  " + a.getValue ());  
}
```


11. Find the First Non-Repeating Character
```java
  
String s = "aabbcdeef";  
 Character c = s.chars ()  
       .mapToObj ( x -> ( char ) x )  
       .collect ( Collectors.groupingBy ( Function.identity () , Collectors.counting () ) )  
       .entrySet ()  
       .stream ()  
       .filter ( x -> x.getValue () == 1 )  
       .map ( x -> x.getKey () ).findFirst ().get ();  
System.out.println (c);
```