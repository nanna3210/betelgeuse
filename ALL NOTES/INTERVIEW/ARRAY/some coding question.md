---
notion_page_id: 3f5db6aa-17a8-8160-bfd6-c66ff795ccb2
---
# Group by word length


## here i have sorted with size like word with 4 comes first then words of length 5  with treemap 

```java
static void main ( String[] args ) {  
    List <String> words = Arrays.asList(  
          "apple",  
          "banana",  
          "avocado",  
          "apricot",  
          "blueberry",  
          "blackberry",  
          "banana",  
          "cherry",  
          "cranberry",  
          "apple",  
          "mango",  
          "melon",  
          "kiwi",  
          "pear",  
          "peach",  
          "plum",  
          "pineapple",  
          "papaya",  
          "orange",  
          "olive"  
    );  
    Map<Integer , List<String >> collection = words.stream ().collect ( Collectors.groupingBy ( x -> x.length () ,  
          TreeMap::new ,  
          Collectors.toList () ) );  
    System.out.println (collection);  
}
```

**4. Group words by first character and count them**

```
a → 3
b → 4
c → 2
...
```

```java
Map<Character , Long > collection = words.stream ().collect ( Collectors.groupingBy ( x -> x.charAt (0) ,  
       TreeMap::new ,  
       Collectors.counting () ) );  
System.out.println (collection);

# {a=4, b=4, c=2, k=1, m=2, o=2, p=5}
```

# Find the longest word in each first-letter group

```java
Map<Character , String > collection = words.stream ().collect ( Collectors.groupingBy ( x -> x.charAt (0) ,  
       TreeMap::new ,  
       Collectors.collectingAndThen ( Collectors.maxBy ( Comparator.comparingInt ( String::length )),Optional::get  
       )) );  
System.out.println (collection);

```

# Group by first character and collect only unique words

```java
Map < Character, Set<String > > collection =  
       words.stream ().collect ( Collectors.groupingBy ( s -> s.charAt ( 0 ) ,  
       TreeMap::new , Collectors.toSet () ) );
```
```java


{a=[apricot, apple, avocado], b=[banana, blueberry, blackberry], c=[cherry, cranberry], k=[kiwi], m=[melon, mango], o=[orange, olive], p=[plum, papaya, pear, pineapple, peach]}


```

#  Group by word length and join the words


```java
Map < Integer, String  > collection =  
       words.stream ().collect ( Collectors.groupingBy ( s -> s.length () ,  
       TreeMap::new , Collectors.joining (",")) );  
System.out.println (collection);

{4=kiwi,pear,plum, 5=apple,apple,mango,melon,peach,olive, 6=banana,banana,cherry,papaya,orange, 7=avocado,apricot, 9=blueberry,cranberry,pineapple, 10=blackberry}
```
