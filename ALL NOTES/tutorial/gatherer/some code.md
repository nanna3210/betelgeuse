---
notion_page_id: 3f5db6aa-17a8-819e-99db-e3a8015853f0
---
```java
var strings = List.of ( "one" , "two" , "three" , "four" , "five" , "six" , "seven" , "eight" , "nine" );  
Gatherer<String , ?,  String > filterMapGatherer = Gatherer.of ( (x, y, z) -> {  
    if ( y.startsWith ( "s" ) ) {  
       z.push ( y );  
    }  
    return true;  
} );  
List < String > list = strings.stream ().gather ( filterMapGatherer ).toList ();  
System.out.println (list);


```


```java
  
  
Gatherer<Integer, ? , Integer> cumulativeSum = Gatherer.ofSequential ( AtomicInteger::new,  
       (state , nums, downstream ) -> {  
          int upddatedNumebr = state.addAndGet ( nums );  
          return downstream.push ( upddatedNumebr );  
          } );  
List < Integer > list = Stream.of ( 10 , 20 , 30 , 40 ).gather ( cumulativeSum ).toList ();  
System.out.println (list);
```