# **Hands-On Examples to Understand Stateless Operations**

Let's practice with examples you can run and modify!

## **1. Basic Stateless Operations Playground**

```java
import java.util.*;
import java.util.stream.*;

public class StatelessPlayground {
    public static void main(String[] args) {
        System.out.println("=== Example 1: Basic Map & Filter ===");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // PURE STATELESS: Each operation is independent
        List<Integer> result = numbers.stream()
            .map(x -> {
                System.out.println("Mapping: " + x + " → " + (x * 2));
                return x * 2;  // No memory of previous elements
            })
            .filter(x -> {
                boolean keep = x > 10;
                System.out.println("Filtering: " + x + " keep? " + keep);
                return keep;  // Decision based ONLY on current element
            })
            .collect(Collectors.toList());
        
        System.out.println("Result: " + result);
        System.out.println("Notice: Each element processed independently!\n");
        
        // EXERCISE: Change the filter to x > 5 and see what happens
    }
}
```

## **2. Visualizing Independence with Threads**

```java
import java.util.*;
import java.util.concurrent.*;

public class ParallelStateless {
    public static void main(String[] args) throws Exception {
        System.out.println("=== Example 2: Parallel Processing ===");
        
        // Create a stream with delay to see parallelism
        List<String> fruits = Arrays.asList("Apple", "Banana", "Cherry", "Date", "Elderberry");
        
        System.out.println("Processing in parallel (notice random order!):");
        
        fruits.parallelStream()
            .map(fruit -> {
                // Simulate some work
                try { Thread.sleep(ThreadLocalRandom.current().nextInt(100, 500)); } 
                catch (InterruptedException e) {}
                
                String result = fruit.toUpperCase();
                System.out.println(Thread.currentThread().getName() + 
                                 " processed: " + fruit + " → " + result);
                return result;
            })
            .forEach(result -> {}); // Just consume
        
        System.out.println("\nWhy random? Each thread works independently!");
        System.out.println("Stateless = No coordination needed between threads.\n");
    }
}
```

## **3. Contrast: Stateless vs Stateful**

```java
import java.util.*;
import java.util.stream.*;

public class CompareStatelessStateful {
    public static void main(String[] args) {
        System.out.println("=== Example 3: Stateless vs Stateful ===");
        
        List<Integer> data = Arrays.asList(3, 1, 4, 1, 5, 9, 2, 6);
        
        System.out.println("Original: " + data);
        
        // PURE STATELESS pipeline
        System.out.println("\n--- Stateless Operations Only ---");
        List<Integer> statelessResult = data.stream()
            .map(x -> x * 10)       // Independent
            .filter(x -> x > 20)    // Independent  
            .collect(Collectors.toList());
        System.out.println("Result: " + statelessResult);
        System.out.println("Notice: Order preserved from original");
        
        // WITH STATEFUL operations
        System.out.println("\n--- With Stateful Operations ---");
        List<Integer> statefulResult = data.stream()
            .distinct()             // STATEful: needs to remember seen elements!
            .sorted()               // STATEful: needs to compare all elements!
            .collect(Collectors.toList());
        System.out.println("Result: " + statefulResult);
        System.out.println("distinct() and sorted() need to 'remember' things!");
        
        // MIXED example
        System.out.println("\n--- Mixed: Stateless between Stateful ---");
        List<Integer> mixedResult = data.stream()
            .distinct()                     // Stateful: remove duplicates
            .map(x -> x * 100)              // Stateless: multiply
            .sorted()                       // Stateful: sort again
            .map(x -> x / 10)               // Stateless: divide  
            .collect(Collectors.toList());
        System.out.println("Mixed result: " + mixedResult);
    }
}
```

## **4. Interactive Explorer**

```java
import java.util.*;
import java.util.function.Function;
import java.util.stream.*;

public class InteractiveExplorer {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        
        System.out.println("=== Stateless Operations Explorer ===\n");
        
        // Create test data
        List<String> words = Arrays.asList("hello", "world", "java", "stream", "example", "test");
        
        while (true) {
            System.out.println("\nCurrent words: " + words);
            System.out.println("\nChoose operation:");
            System.out.println("1. map - Convert to uppercase");
            System.out.println("2. map - Add exclamation");
            System.out.println("3. filter - Keep words > 4 chars");
            System.out.println("4. filter - Keep words with 'a'");
            System.out.println("5. map - Get first character");
            System.out.println("6. Reset to original");
            System.out.println("7. Custom operation");
            System.out.println("0. Exit");
            
            System.out.print("\nYour choice: ");
            int choice = scanner.nextInt();
            scanner.nextLine(); // consume newline
            
            if (choice == 0) break;
            
            Stream<String> stream = words.stream();
            
            switch (choice) {
                case 1:
                    words = stream.map(String::toUpperCase)
                                 .collect(Collectors.toList());
                    break;
                case 2:
                    words = stream.map(s -> s + "!")
                                 .collect(Collectors.toList());
                    break;
                case 3:
                    words = stream.filter(s -> s.length() > 4)
                                 .collect(Collectors.toList());
                    break;
                case 4:
                    words = stream.filter(s -> s.contains("a"))
                                 .collect(Collectors.toList());
                    break;
                case 5:
                    words = stream.map(s -> String.valueOf(s.charAt(0)))
                                 .collect(Collectors.toList());
                    break;
                case 6:
                    words = Arrays.asList("hello", "world", "java", "stream", "example", "test");
                    break;
                case 7:
                    System.out.print("Enter custom transformation (e.g., 's -> s + s'): ");
                    String lambda = scanner.nextLine();
                    // Simple evaluation (for demo - in real code use proper parsing)
                    if (lambda.contains("+")) {
                        words = stream.map(s -> s + s)
                                     .collect(Collectors.toList());
                    }
                    break;
            }
            
            System.out.println("\nAfter operation: " + words);
            System.out.println("Each word was processed independently!");
        }
        
        scanner.close();
    }
}
```

## **5. Challenge Problems**

```java
import java.util.*;
import java.util.stream.*;

public class Challenges {
    public static void main(String[] args) {
        System.out.println("=== Challenge Problems ===\n");
        
        // Data
        List<Integer> numbers = Arrays.asList(5, 12, 8, 20, 3, 15, 7, 18);
        
        // CHALLENGE 1: Find all numbers that when doubled are between 20 and 30
        System.out.println("Challenge 1: Numbers where double is between 20-30");
        List<Integer> challenge1 = numbers.stream()
            .map(x -> x * 2)
            .filter(x -> x >= 20 && x <= 30)
            .collect(Collectors.toList());
        System.out.println("Result: " + challenge1);
        
        // CHALLENGE 2: Process a list of names
        List<String> names = Arrays.asList("alice", "bob", "charlie", "diana", "eve");
        System.out.println("\nChallenge 2: Process names");
        System.out.println("Original: " + names);
        
        // Your task: Create a pipeline that:
        // 1. Makes names uppercase
        // 2. Adds a greeting prefix
        // 3. Only keeps names with <= 5 chars after transformation
        // Try it yourself before looking at solution!
        
        // Solution:
        List<String> challenge2 = names.stream()
            .map(String::toUpperCase)
            .map(name -> "Hello " + name)
            .filter(greeting -> greeting.length() <= 15) // "Hello " + name
            .collect(Collectors.toList());
        System.out.println("Result: " + challenge2);
        
        // CHALLENGE 3: Debugging exercise
        System.out.println("\nChallenge 3: Find the bug!");
        List<Integer> data = Arrays.asList(1, 2, 3, 4, 5);
        
        // This is supposed to square numbers and keep only even results
        // But it has a logical error - can you spot it?
        List<Integer> buggy = data.stream()
            .map(x -> x * x)
            .filter(x -> x % 2 == 0)  // What's wrong here?
            .collect(Collectors.toList());
        
        System.out.println("Buggy result: " + buggy);
        System.out.println("Hint: Check which squares are even vs original numbers");
        
        // Fixed version:
        List<Integer> fixed = data.stream()
            .filter(x -> x % 2 == 0)  // Filter FIRST, then square
            .map(x -> x * x)
            .collect(Collectors.toList());
        System.out.println("Fixed result: " + fixed);
    }
}
```

## **6. Real-World Simulation**

```java
import java.util.*;

class Order {
    String id;
    double amount;
    String currency;
    
    Order(String id, double amount, String currency) {
        this.id = id;
        this.amount = amount;
        this.currency = currency;
    }
    
    @Override
    public String toString() {
        return id + ": " + amount + " " + currency;
    }
}

public class RealWorldExample {
    public static void main(String[] args) {
        System.out.println("=== Real-World: Order Processing ===\n");
        
        List<Order> orders = Arrays.asList(
            new Order("ORD001", 100.0, "USD"),
            new Order("ORD002", 250.0, "EUR"),
            new Order("ORD003", 50.0, "USD"),
            new Order("ORD004", 300.0, "GBP"),
            new Order("ORD005", 75.0, "EUR")
        );
        
        System.out.println("Original orders:");
        orders.forEach(System.out::println);
        
        // Stateless processing pipeline
        System.out.println("\nProcessing pipeline (all stateless):");
        System.out.println("1. Convert all to USD");
        System.out.println("2. Apply discount for orders > $100");
        System.out.println("3. Add tax");
        System.out.println("4. Format for display\n");
        
        List<String> processedOrders = orders.stream()
            // Each conversion is independent
            .map(order -> {
                double rate = switch(order.currency) {
                    case "USD" -> 1.0;
                    case "EUR" -> 1.1;
                    case "GBP" -> 1.3;
                    default -> 1.0;
                };
                return new Order(order.id, order.amount * rate, "USD");
            })
            // Each discount decision is independent
            .map(order -> {
                double discount = order.amount > 100 ? 0.9 : 1.0;
                return new Order(order.id, order.amount * discount, "USD");
            })
            // Each tax calculation is independent
            .map(order -> {
                return new Order(order.id, order.amount * 1.08, "USD");
            })
            // Each formatting is independent
            .map(order -> {
                return String.format("Order %s: $%.2f", order.id, order.amount);
            })
            .collect(Collectors.toList());
        
        System.out.println("Processed orders:");
        processedOrders.forEach(System.out::println);
        
        System.out.println("\nKey Insight:");
        System.out.println("- Each order processed independently");
        System.out.println("- Could process all orders in parallel");
        System.out.println("- Order ORD002 doesn't 'know' about ORD001");
        System.out.println("- No shared state between operations");
    }
}
```

## **How to Run These Examples:**

1. **Save each example in separate `.java` files**
2. **Compile and run:**
```bash
javac StatelessPlayground.java
java StatelessPlayground
```

3. **Experiment by:**
   - Changing values in the arrays
   - Modifying the lambda expressions
   - Adding `.parallel()` to see parallel processing
   - Creating your own operations

## **Key Experiments to Try:**

1. **Add print statements** inside lambdas to see order of execution
2. **Insert `.parallel()`** to see how stateless operations parallelize easily
3. **Try to "cheat"** - can you make a stateless operation remember something?
4. **Compare performance** with large datasets (10,000+ elements)

The key insight: **Stateless operations are like mathematical functions `f(x)`** - they only care about their input, not what came before or what comes after!


