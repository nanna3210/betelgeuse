---
notion_page_id: 3f5db6aa-17a8-8148-a7c7-f4e3a7b7fab6
---
# 012. Contains Duplicate

## Summary
Detect if any value appears at least twice.

## Pattern
Hash set to track seen values.

## Approach
Add elements to a set; if an element is already present, duplicate exists.

## Step-by-Step
1. Create an empty set.
2. For each number, if it is already in the set, return true.
3. Otherwise add it to the set.
4. If loop ends, return false.

## Example
Input: [1, 2, 3, 1]
Output: true

## Code Skeleton (Java)
```java
boolean containsDuplicate(int[] nums) {
    Set<Integer> seen = new HashSet<>();
    for (int x : nums) {
        if (seen.contains(x)) return true;
        seen.add(x);
    }
    return false;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Scan array]
  B --> C{value in set?}
  C -->|Yes| D[Return true]
  C -->|No| E[Add to set]
  E --> B
  B --> F[Return false]
```



```java
  
public class NannaTest {  
  
    public static void main ( String[] args ) throws IOException {  
       int[] arr = {1, 2, 3, 1};  
       boolean result = containsDuplicate ( arr );  
       System.out.println (result);  
    }  
          
private static boolean containsDuplicate ( int[] arr ) {  
       HashSet < Integer > hashSet = new HashSet <> ();  
       for ( int i = 0 ; i <arr.length  ; i++ ) {  
          if ( hashSet.contains ( arr[ i ] ) ) {  
             return true;  
          }  
          else {  
             hashSet.add ( arr[ i ] );  
          }  
       }  
       return false;  
          
}
```


# more simplified 
```java 
private static boolean containsDuplicate(int[] arr) {
    HashSet<Integer> set = new HashSet<>();

    for (int num : arr) {
        if (!set.add(num)) {   // add returns false if element already exists
            return true;
        }
    }

    return false;
}
```

# stream version 
```java 
private static boolean containsDuplicate(int[] arr) {
    return Arrays.stream(arr).distinct().count() != arr.length;
}
```

```java
private static boolean containsDuplicate(int[] arr) {
    return Arrays.stream(arr)
            .boxed()
            .collect(Collectors.toSet())
            .size() != arr.length;
}
```

```java
Set<Integer> set = new HashSet<>();
boolean hasDuplicate = Arrays.stream(arr)
                             .anyMatch(x -> !set.add(x));
```

```java
private static boolean containsDuplicate ( int[] arr ) {  
    HashSet < Integer > hashSet = new HashSet <> ();  
    List < Integer >    list    = Arrays.stream ( arr ).boxed ().filter ( x -> !hashSet.add ( x ) ).toList ();  
    if ( list.size () > 0 ) {  
       return true;  
    }    return false;  
}
```