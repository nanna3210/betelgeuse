---
notion_page_id: 3f5db6aa-17a8-812e-8872-e17b23cc6528
---
Collectors.groupingBy(
    <KEY_MAPPER>,      // function to extract the key (e.g. User::getCity)
    <VALUE_COLLECTOR>  // downstream collector to define how values should be grouped
)

- First argument = **key selector**
    
- Second argument = **value aggregator (collector)**

```java
Map<String, List<User>> grouped = users.stream()
    .collect(Collectors.groupingBy(User::getCity));

```
- Only **key selector** is provided.
    
- Java **automatically uses `Collectors.toList()`** as the value aggregator.

```java
TreeMap < String, Set < User > > collect = users.stream ().collect ( Collectors.groupingBy ( User::getCity ,              // 👈 key selector       TreeMap::new ,               // 👈 custom map supplier (sorted map)       Collectors.toSet () ) );
```
custom map 

__________________
```java
Input:
[ User("Alice", ..., "Paris"), User("Bob", ..., "Paris"), User("Alice", ..., "Paris") ]

Output:
"Paris" -> [Alice, Bob]   // Set, so "Alice" appears only once

```

```java
Map<String, List<String>> namesByCity = users.stream()
    .collect(Collectors.groupingBy(
        User::getCity,
        Collectors.mapping(User::getName, Collectors.toList())
    ));
o/p  {Delhi=[Fiona, George, Mike], New York=[Alice, Charlie, Kevin], Tokyo=[Laura, Nina], Berlin=[Hannah, Julia], London=[Bob, Ian], Paris=[Diana, Edward, Oscar]}
```
SummarizingInt 
```java
Map < String, IntSummaryStatistics > collect = users.stream ().  
       collect ( Collectors.groupingBy ( User::getCity , Collectors.summarizingInt ( User::getAge ) ) );  
System.out.println (collect.get ( "Delhi" ).getSum ());

op -----------  161
```

```java
Map < String, IntSummaryStatistics > collect = users.stream ().collect ( Collectors.groupingBy ( User::getCity , Collectors.summarizingInt ( User::getAge ) ) );  
System.out.println (collect);

/*
op : {Delhi=IntSummaryStatistics{count=3, sum=161, min=30, average=53.666667, max=67}, New York=IntSummaryStatistics{count=3, sum=114, min=16, average=38.000000, max=81}, Tokyo=IntSummaryStatistics{count=2, sum=45, min=19, average=22.500000, max=26}, Berlin=IntSummaryStatistics{count=2, sum=67, min=12, average=33.500000, max=55}, London=IntSummaryStatistics{count=2, sum=55, min=22, average=27.500000, max=33}, Paris=IntSummaryStatistics{count=3, sum=130, min=13, average=43.333333, max=72}}

*/





```
Diagram 

Stream<User>
    ↓
groupingBy(keySelector, downstreamCollector)
 ├─ Key: User::getCity
 └─ Downstream Collector
      ├─ toList()
      ├─ toSet()
      ├─ counting()
      ├─ averagingInt(...)
      ├─ summingInt(...)
      ├─ summarizingInt(...)
      ├─ mapping(..., ...)
      ├─ joining(...)
      ├─ reducing(...)
      ├─ Nested groupingBy()
      └─ collectingAndThen(...)
- `toList()`, `toSet()` → collect elements into collections
    
- `counting()` → count how many in each group
    
- `averagingInt()`, `summingInt()` → numeric aggregates
    
- `summarizingInt()` → full stats: min, max, sum, avg
    
- `mapping(fn, collector)` → transform values before collecting
    
- `joining(", ")` → build CSV strings
    
- `reducing()` → advanced custom reduction logic
    
- `collectingAndThen()` → post-process collected result
    
- **Nested `groupingBy()`** → e.g., group by city, then by age range
    

Let me know if you'd like a **nested grouping diagram** or real code+output combinations!

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

