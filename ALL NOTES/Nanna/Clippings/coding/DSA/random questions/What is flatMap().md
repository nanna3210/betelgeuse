---
notion_page_id: 3f5db6aa-17a8-81ac-83f6-df910004ef9d
---
I'll teach you `flatMap()` with a clear progression from simple to complex examples.

## What is flatMap()?

**flatMap()** transforms each element of a Stream into zero or more elements, then flattens all those streams into a single stream.

**Think of it as:** `map()` + `flatten()` = `flatMap()`

- `map()`: 1 input → 1 output
- `flatMap()`: 1 input → 0 or more outputs (collected into a single stream)

---

## Level 1: Basic Example - Splitting Strings

```java
import java.util.*;
import java.util.stream.*;

public class BasicFlatMap {
    public static void main(String[] args) {
        List<String> sentences = Arrays.asList(
            "Hello World",
            "Java Streams",
            "flatMap is powerful"
        );
        
        // Without flatMap (returns Stream<String[]>)
        Stream<String[]> wordArrays = sentences.stream()
            .map(sentence -> sentence.split(" "));
        
        // With flatMap (returns Stream<String>)
        Stream<String> words = sentences.stream()
            .flatMap(sentence -> Arrays.stream(sentence.split(" ")));
        
        words.forEach(System.out::println);
        // Output: Hello, World, Java, Streams, flatMap, is, powerful
    }
}
```
![pasted image 20260912205526.png](.assets/obsidian-1796022676920/Nanna-Pasted-image-20260912205526.png)
![pasted image 20260912205729.png](.assets/obsidian-1796022676920/Nanna-Pasted-image-20260912205729.png)
```java
Stream<String> words = sentences.stream()
    .flatMap(sentence -> sentence.split(" "));
```
it **will not compile**.

### Why?

The important thing is the return type of the lambda.

```
sentence -> sentence.split(" ")
```

`split()` returns:

```
String[]
```

But `flatMap()` expects the lambda to return a **Stream**:

```
Function<T, Stream<R>>
```

So Java sees:

```
sentence
   ↓
sentence.split(" ")
   ↓
String[]
```

But `flatMap()` requires:

```
sentence
   ↓
some Stream<String>
```

Therefore:
### The key distinction

|Code|Lambda returns|Result|
|---|---|---|
|`map(s -> s.split(" "))`|`String[]`|`Stream<String[]>`|
|`flatMap(s -> Arrays.stream(s.split(" ")))`|`Stream<String>`|`Stream<String>`|
|`flatMap(s -> s.split(" "))`|`String[]`|❌ Compile error|

---

## Level 2: Working with Lists of Lists

```java
public class FlatMapLists {
    public static void main(String[] args) {
        List<List<Integer>> listOfLists = Arrays.asList(
            Arrays.asList(1, 2, 3),
            Arrays.asList(4, 5),
            Arrays.asList(6, 7, 8, 9)
        );
        
        // Flatten all lists into one stream of integers
        List<Integer> allNumbers = listOfLists.stream()
            .flatMap(List::stream)  // Method reference
            .collect(Collectors.toList());
        
        System.out.println(allNumbers);  // [1, 2, 3, 4, 5, 6, 7, 8, 9]
        
        // Sum all numbers
        int sum = listOfLists.stream()
            .flatMap(List::stream)
            .mapToInt(Integer::intValue)
            .sum();
        
        System.out.println("Sum: " + sum);  // 45
    }
}
```

---

## Level 3: Working with Optional

```java
public class FlatMapOptional {
    public static void main(String[] args) {
        List<Optional<String>> optionals = Arrays.asList(
            Optional.of("Apple"),
            Optional.empty(),
            Optional.of("Banana"),
            Optional.of("Cherry"),
            Optional.empty()
        );
        
        // Remove empty Optionals and get values
        List<String> fruits = optionals.stream()
            .flatMap(Optional::stream)  // Java 9+ - converts Optional to Stream
            .collect(Collectors.toList());
        
        System.out.println(fruits);  // [Apple, Banana, Cherry]
        
        // Without flatMap (more verbose)
        List<String> fruitsVerbose = optionals.stream()
            .filter(Optional::isPresent)
            .map(Optional::get)
            .collect(Collectors.toList());
    }
}
```

---

## Level 4: Custom Objects - One-to-Many Relationship

```java
class Customer {
    private String name;
    private List<String> phoneNumbers;
    
    public Customer(String name, List<String> phoneNumbers) {
        this.name = name;
        this.phoneNumbers = phoneNumbers;
    }
    
    public String getName() { return name; }
    public List<String> getPhoneNumbers() { return phoneNumbers; }
}

public class FlatMapCustomObjects {
    public static void main(String[] args) {
        List<Customer> customers = Arrays.asList(
            new Customer("Alice", Arrays.asList("555-1111", "555-1112")),
            new Customer("Bob", Arrays.asList("555-2221")),
            new Customer("Charlie", Arrays.asList("555-3331", "555-3332", "555-3333"))
        );
        
        // Get all phone numbers from all customers
        List<String> allPhoneNumbers = customers.stream()
            .flatMap(customer -> customer.getPhoneNumbers().stream())
            .collect(Collectors.toList());
        
        System.out.println(allPhoneNumbers);
        // [555-1111, 555-1112, 555-2221, 555-3331, 555-3332, 555-3333]
        
        // With customer name attached
        List<String> customerPhoneEntries = customers.stream()
            .flatMap(customer -> customer.getPhoneNumbers().stream()
                .map(phone -> customer.getName() + ": " + phone))
            .collect(Collectors.toList());
        
        customerPhoneEntries.forEach(System.out::println);
        // Alice: 555-1111
        // Alice: 555-1112
        // Bob: 555-2221
        // Charlie: 555-3331
        // ...
    }
}
```

---

## Level 5: Complex Mapping - Cartesian Product

```java
public class FlatMapCartesian {
    public static void main(String[] args) {
        List<String> colors = Arrays.asList("Red", "Blue");
        List<String> sizes = Arrays.asList("S", "M", "L");
        
        // Create all combinations (Cartesian product)
        List<String> combinations = colors.stream()
            .flatMap(color -> sizes.stream()
                .map(size -> color + "-" + size))
            .collect(Collectors.toList());
        
        System.out.println(combinations);
        // [Red-S, Red-M, Red-L, Blue-S, Blue-M, Blue-L]
    }
}
```

---

## Level 6: Real-World Example - Processing Nested Data

```java
class Order {
    private int orderId;
    private List<OrderItem> items;
    
    public Order(int orderId, List<OrderItem> items) {
        this.orderId = orderId;
        this.items = items;
    }
    
    public List<OrderItem> getItems() { return items; }
    public int getOrderId() { return orderId; }
}

class OrderItem {
    private String product;
    private int quantity;
    private double price;
    
    public OrderItem(String product, int quantity, double price) {
        this.product = product;
        this.quantity = quantity;
        this.price = price;
    }
    
    public double getTotal() { return quantity * price; }
    public String getProduct() { return product; }
}

public class FlatMapRealWorld {
    public static void main(String[] args) {
        List<Order> orders = Arrays.asList(
            new Order(1, Arrays.asList(
                new OrderItem("Laptop", 1, 999.99),
                new OrderItem("Mouse", 2, 25.50)
            )),
            new Order(2, Arrays.asList(
                new OrderItem("Monitor", 2, 299.99)
            )),
            new Order(3, Arrays.asList(
                new OrderItem("Keyboard", 3, 45.00),
                new OrderItem("Headset", 1, 89.99),
                new OrderItem("USB Cable", 5, 12.99)
            ))
        );
        
        // Get all items from all orders
        List<OrderItem> allItems = orders.stream()
            .flatMap(order -> order.getItems().stream())
            .collect(Collectors.toList());
        
        System.out.println("Total items: " + allItems.size());  // 7
        
        // Get all product names
        List<String> products = orders.stream()
            .flatMap(order -> order.getItems().stream())
            .map(OrderItem::getProduct)
            .collect(Collectors.toList());
        
        System.out.println("Products: " + products);
        // [Laptop, Mouse, Monitor, Keyboard, Headset, USB Cable]
        
        // Calculate total revenue
        double totalRevenue = orders.stream()
            .flatMap(order -> order.getItems().stream())
            .mapToDouble(OrderItem::getTotal)
            .sum();
        
        System.out.printf("Total Revenue: $%.2f\n", totalRevenue);
        // Total Revenue: $2164.45
    }
}
```

---

## Level 7: Multiple flatMap() Operations

```java
public class FlatMapMultiple {
    public static void main(String[] args) {
        List<String> words = Arrays.asList("hello", "world");
        
        // Get all unique characters from all words
        List<Character> characters = words.stream()
            .flatMap(word -> Arrays.stream(word.split("")))  // String[] -> Stream<String>
            .map(ch -> ch.charAt(0))                          // String -> Character
            .distinct()
            .collect(Collectors.toList());
        
        System.out.println(characters);  // [h, e, l, o, w, r, d]
        
        // Multiple flatMaps
        List<Integer> numbers = Arrays.asList(1, 2, 3);
        
        // Generate pairs where first < second
        List<int[]> pairs = numbers.stream()
            .flatMap(i -> numbers.stream()
                .filter(j -> i < j)
                .map(j -> new int[]{i, j}))
            .collect(Collectors.toList());
        
        pairs.forEach(pair -> 
            System.out.println(Arrays.toString(pair)));
        // [1, 2], [1, 3], [2, 3]
    }
}
```

---

## Key Differences: map() vs flatMap()

```java
public class MapVsFlatMap {
    public static void main(String[] args) {
        List<List<Integer>> nested = Arrays.asList(
            Arrays.asList(1, 2),
            Arrays.asList(3, 4)
        );
        
        // map() - preserves structure (Stream<List<Integer>>)
        Stream<List<Integer>> mapped = nested.stream()
            .map(list -> list.stream().map(x -> x * 2).collect(Collectors.toList()));
        
        // flatMap() - flattens structure (Stream<Integer>)
        Stream<Integer> flatMapped = nested.stream()
            .flatMap(list -> list.stream().map(x -> x * 2));
        
        // Summary:
        // map():   1 element → 1 element (same structure)
        // flatMap: 1 element → N elements (flattens structure)
    }
}
```

---

## Common Use Cases

| Use Case | Example |
|----------|---------|
| Flatten nested collections | `list.stream().flatMap(List::stream)` |
| Split strings into words | `flatMap(s -> Arrays.stream(s.split(" ")))` |
| Handle Optional values | `flatMap(Optional::stream)` |
| Cartesian products | `flatMap(a -> b.stream().map(b -> combine(a,b)))` |
| One-to-many relationships | `flatMap(parent -> parent.getChildren().stream())` |

---

## Performance Tip

`flatMap()` is **lazy** - it doesn't create intermediate collections. The flattening happens as elements are consumed, making it memory-efficient even with large datasets.

**Remember:** The function passed to `flatMap()` must return a **Stream** (or array/collection that can be converted to Stream).