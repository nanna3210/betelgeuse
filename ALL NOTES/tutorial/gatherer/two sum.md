
Here's the Two Sum problem solved using Java's **Gatherer API** (introduced in JDK 22 as a preview, finalized in JDK 24). The Gatherer API extends the Stream pipeline with custom intermediate operations — making it possible to carry stateful logic like building a running index map inline.Here's the complete implementation:

![two_sum_gatherer_flow.svg](.assets/obsidian-1796022676920/tutorial-two_sum_gatherer_flow.svg)


```java
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Gatherer;
import java.util.stream.IntStream;

public class TwoSum {

    /**
     * Returns a Gatherer that emits int[]{i, j} when nums[i] + nums[j] == target.
     * State: a HashMap<Integer, Integer> mapping each seen value → its index.
     */
    static Gatherer<Integer, Map<Integer, Integer>, int[]> twoSumGatherer(int[] nums, int target) {
        return Gatherer.ofSequential(
            // initializer — creates the mutable state (seen-values map)
            HashMap::new,

            // integrator — called once per stream element (index i)
            Gatherer.Integrator.ofGreedy((seen, i, downstream) -> {
                int complement = target - nums[i];
                if (seen.containsKey(complement)) {
                    // Push the result pair and signal we're done
                    return downstream.push(new int[]{seen.get(complement), i});
                }
                seen.put(nums[i], i);
                return true; // keep going
            })
        );
    }

    static Optional<int[]> twoSum(int[] nums, int target) {
        return IntStream.range(0, nums.length)
            .boxed()
            .gather(twoSumGatherer(nums, target))
            .findFirst();
    }

    public static void main(String[] args) {
        int[] nums = {2, 7, 11, 15};
        int target = 9;

        twoSum(nums, target).ifPresentOrElse(
            result -> System.out.printf("Indices: [%d, %d]%n", result[0], result[1]),
            () -> System.out.println("No solution found")
        );
        // Output: Indices: [0, 1]
    }
}
```

**How the Gatherer works:**

The `Gatherer` interface has four lifecycle hooks. We only need two here:

- `initializer()` — runs once to create the shared state, a `HashMap<Integer, Integer>` that maps each value we've seen to its index.
- `integrator()` — runs per element (each index `i`). It checks whether `target - nums[i]` is already in the map. If yes, it pushes the answer pair to downstream and returns `false` to short-circuit. If no, it records `nums[i] → i` and returns `true` to continue.

Using `Gatherer.Integrator.ofGreedy()` is appropriate here because short-circuiting is handled by the downstream returning `false` from `push()`, not by the integrator itself — the `ofGreedy` variant skips the overhead of checking cancellation on every step.

**Complexity:** O(n) time, O(n) space — same as the classic HashMap approach, expressed as a composable stream operation.

> Requires JDK 24+ (GA) or JDK 22/23 with `--enable-preview`.