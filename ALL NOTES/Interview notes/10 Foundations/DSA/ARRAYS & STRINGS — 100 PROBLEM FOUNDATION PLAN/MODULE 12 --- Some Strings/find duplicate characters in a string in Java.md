---
notion_page_id: 3f5db6aa-17a8-810d-b768-e0942922bd1e
---
```java
public static void main(String[] args) {  
    String sampleString  = " hello World ";  
    HashMap < Character, Integer > freqMap = new HashMap <> ();  
    char[] charArray     = sampleString.toCharArray ();  
    for ( Character ch : charArray ) {  
       if ( freqMap.containsKey ( ch ) ) {  
          freqMap.put ( ch , freqMap.get ( ch ) + 1 );  
       }  
       else {  
          freqMap.put ( ch , 1 );  
       }  
    }  
    Set < Character > characters = freqMap.keySet ();  
    for ( Character ch : characters ) {  
       if ( freqMap.get ( ch ) > 1 ) {  
          System.out.println (ch + " occurs " + freqMap.get ( ch ) + " times");  
       }  
    }  
}
```


# GETor Default
```java 
String sampleString  = " hello World ";  
HashMap < Character, Integer > freqMap = new HashMap <> ();  
char[] charArray     = sampleString.toCharArray ();  
for ( Character ch : charArray ) {  
    freqMap.put ( ch , freqMap.getOrDefault ( ch , 0 ) + 1 );  
    }  
System.out.println (freqMap);
```



# using stream with order 
```java
String sampleString  = "Better Butter";  
HashMap < Character, Integer > freqMap = new HashMap <> ();  
Map < Character, Long > collect =  
       sampleString.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () , LinkedHashMap::new, Collectors.counting () ) );  
List < Character > list = collect.entrySet ().stream ().filter ( x -> x.getValue () > 1 ).map ( x -> x.getKey () ).toList ();  
System.out.println (list);
```


```java 
Map<Character, Integer> map = new HashMap<>();

for (char ch : str.toCharArray()) {
    map.compute(ch, (k, v) -> (v == null) ? 1 : v + 1);
}
```

```java 
Set<Character> seen = new HashSet<>();
Set<Character> duplicates = new HashSet<>();

for (char ch : str.toCharArray()) {
    if (!seen.add(ch)) {
        duplicates.add(ch);
    }
}

System.out.println(duplicates);
```



```java 
for (int i = 0; i < str.length(); i++) {
    for (int j = i + 1; j < str.length(); j++) {
        if (str.charAt(i) == str.charAt(j)) {
            System.out.println(str.charAt(i));
            break;
        }
    }
}
```