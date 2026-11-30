# Understanding `flatMap` in Java Streams

`flatMap` is an intermediate operation in Java's Stream API that performs two main functions:

1. **Mapping**: Transforms each element of the stream into another stream (just like `map` would)
2. **Flattening**: Then combines ("flattens") all these resulting streams into one single stream

## How `flatMap` Works

### Basic Syntax
```java
stream.flatMap(element -> streamProducer(element))
```

### Comparison with `map`

| Operation | Input | Output | Behavior |
|-----------|-------|--------|----------|
| `map`     | Stream<T> | Stream<R> | Transforms each T to one R |
| `flatMap` | Stream<T> | Stream<R> | Transforms each T to multiple R's (as a stream) and flattens them |

## Key Characteristics

1. **One-to-Many Transformation**: Each input element can produce zero, one, or many output elements
2. **Stream Flattening**: Nested streams are "flattened" into a single stream
3. **Lazy Evaluation**: Like other stream operations, it's only executed when a terminal operation is called

## Practical Examples

### Example 1: Splitting strings into words
```java
List<String> sentences = Arrays.asList("Hello world", "Java streams", "FlatMap example");

List<String> words = sentences.stream()
    .flatMap(sentence -> Arrays.stream(sentence.split(" ")))
    .collect(Collectors.toList());

// Result: ["Hello", "world", "Java", "streams", "FlatMap", "example"]
```

### Example 2: Extracting characters from strings
```java
List<String> words = Arrays.asList("cat", "dog");

List<String> letters = words.stream()
    .flatMap(word -> word.chars().mapToObj(c -> String.valueOf((char)c)))
    .collect(Collectors.toList());

// Result: ["c", "a", "t", "d", "o", "g"]
```

### Example 3: Working with nested collections
```java
List<List<Integer>> numberLists = Arrays.asList(
    Arrays.asList(1, 2),
    Arrays.asList(3, 4, 5),
    Arrays.asList(6)
);

List<Integer> allNumbers = numberLists.stream()
    .flatMap(Collection::stream)
    .collect(Collectors.toList());

// Result: [1, 2, 3, 4, 5, 6]
```

## When to Use `flatMap`

- When each element in your stream should produce multiple elements in the output
- When you need to "flatten" nested collections or arrays
- When you want to combine multiple streams into one
- When working with Optional to flatten `Optional<Optional<T>>` to `Optional<T>`

Remember that `flatMap` is particularly useful when dealing with hierarchical or nested data structures that you want to process as a single, flat stream.

# Calculating Maximum Sum of Three Elements

To modify your code to find the maximum sum of three elements (triplets) from the array, you'll need to create a triple nested stream structure. Here's how to do it:

## Solution for Triplet Sums

```java
int[] arrayTwo = {5, 7, 3, 1, 3};

int max = IntStream.range(0, arrayTwo.length)
    .flatMap(i -> IntStream.range(i + 1, arrayTwo.length)
        .flatMap(j -> IntStream.range(j + 1, arrayTwo.length)
            .map(k -> arrayTwo[i] + arrayTwo[j] + arrayTwo[k])))
    .max()
    .getAsInt();

System.out.println(max); // Output: 15 (5+7+3)
```

## How This Works

1. **Outer Stream (i)**: Iterates through all possible first elements (indices 0 to n-3)
2. **Middle Stream (j)**: For each i, iterates through possible second elements (i+1 to n-2)
3. **Inner Stream (k)**: For each j, iterates through possible third elements (j+1 to n-1)
4. **Sum Calculation**: For each valid (i,j,k) triplet, calculates arrayTwo[i] + arrayTwo[j] + arrayTwo[k]
5. **Finding Maximum**: The `max()` operation finds the highest sum

## Alternative Approach (More Readable)

If you prefer more readable code with intermediate variables:

```java
int max = IntStream.range(0, arrayTwo.length - 2)
    .flatMap(i -> IntStream.range(i + 1, arrayTwo.length - 1)
        .flatMap(j -> IntStream.range(j + 1, arrayTwo.length)
            .map(k -> arrayTwo[i] + arrayTwo[j] + arrayTwo[k])))
    .max()
    .orElse(0); // Default value if array has less than 3 elements
```

## Example Breakdown

For array `[5, 7, 3, 1, 3]`, the triplets and their sums are:

| i | j | k | Elements       | Sum |
|---|---|---|---------------|-----|
| 0 | 1 | 2 | 5, 7, 3       | 15  |
| 0 | 1 | 3 | 5, 7, 1       | 13  |
| 0 | 1 | 4 | 5, 7, 3       | 15  |
| 0 | 2 | 3 | 5, 3, 1       | 9   |
| 0 | 2 | 4 | 5, 3, 3       | 11  |
| 0 | 3 | 4 | 5, 1, 3       | 9   |
| 1 | 2 | 3 | 7, 3, 1       | 11  |
| 1 | 2 | 4 | 7, 3, 3       | 13  |
| 1 | 3 | 4 | 7, 1, 3       | 11  |
| 2 | 3 | 4 | 3, 1, 3       | 7   |

The maximum sum is 15 (from 5+7+3 and 5+7+3).

## Important Notes

1. The ranges are adjusted to avoid index out of bounds:
   - Outer stream goes to `length-2`
   - Middle stream goes to `length-1`
   - Inner stream goes to `length`

2. For arrays with fewer than 3 elements, consider using `orElse()` to provide a default value

3. This approach generates all possible unique triplets without repetition (where i < j < k)