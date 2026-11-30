---
notion_page_id: 3f5db6aa-17a8-81fd-8b32-dccb04eff3c9
---
## Breaking It Down

---

### What is this class overall?

A use case that handles **fund transfers between accounts**, but supports **multiple transfer channels** (e.g. INTERNAL, SWIFT, ACH) using the **Strategy Pattern**.

---

### The Dependencies

```java
private final AccountRepository accountRepository;
private final FundTransferRepository fundTransferRepository;
private final Map<ChannelType, FundTransferChannelStrategy> channelStrategies;
```

|Dependency|Role|
|---|---|
|`accountRepository`|Find sender/receiver accounts|
|`fundTransferRepository`|Save the transfer record|
|`channelStrategies`|A map of **how to transfer** based on channel type|

Notice the constructor takes a `List` but stores a `Map` — this is the interesting part.

---

### The Constructor Magic

```java
public TransferFundsUseCase(..., List<FundTransferChannelStrategy> channelStrategies) {
```

Spring **automatically injects ALL beans** that implement `FundTransferChannelStrategy` as a list. So if you have:

```java
@Component
public class InternalTransferStrategy implements FundTransferChannelStrategy {
    public ChannelType channelType() { return ChannelType.INTERNAL; }
}

@Component
public class SwiftTransferStrategy implements FundTransferChannelStrategy {
    public ChannelType channelType() { return ChannelType.SWIFT; }
}

@Component
public class AchTransferStrategy implements FundTransferChannelStrategy {
    public ChannelType channelType() { return ChannelType.ACH; }
}
```

Spring injects:

```
List → [InternalTransferStrategy, SwiftTransferStrategy, AchTransferStrategy]
```

---

### Converting List → Map

```java
this.channelStrategies = channelStrategies.stream()
        .collect(Collectors.toUnmodifiableMap(
                FundTransferChannelStrategy::channelType,  // key
                Function.identity(),                        // value (the strategy itself)
                (existing, replacement) -> {                // duplicate handler
                    throw new IllegalStateException(
                        "Duplicate strategy registered for channel " + existing.channelType());
                }
        ));
```

This transforms the list into a map for **fast lookup by channel type**:

```
List (before)                        Map (after)
──────────────────────           ──────────────────────────────────────
InternalTransferStrategy   →     INTERNAL → InternalTransferStrategy
SwiftTransferStrategy      →     SWIFT    → SwiftTransferStrategy
AchTransferStrategy        →     ACH      → AchTransferStrategy
```

So later in `execute()` you can do:

```java
// instead of looping through a list every time...
channelStrategies.get(command.channelType())  // O(1) instant lookup ✅
```

---

### The Duplicate Guard

```java
(existing, replacement) -> {
    throw new IllegalStateException(
        "Duplicate strategy registered for channel " + existing.channelType());
}
```

This is a **merge function** — it fires if two strategies have the same `channelType()`. Instead of silently picking one, it **crashes at startup** and tells you exactly what went wrong.

```
App starts → two SWIFT strategies found → IllegalStateException → fix your code
```

Fail fast at startup rather than silently misbehaving at runtime. Very defensive, very smart.

---

### `toUnmodifiableMap` — Why?

```java
Collectors.toUnmodifiableMap(...)
```

Once built, **nobody can add/remove strategies at runtime**. The map is locked. This makes sense because:

- Strategies are registered at startup
- Changing them at runtime would be dangerous
- Immutability = predictable behavior

---

### The Strategy Pattern — Big Picture

```
TransferFundsUseCase
        │
        │  command.channelType() = SWIFT
        │
        ▼
channelStrategies.get(SWIFT)
        │
        ▼
SwiftTransferStrategy.execute()   ← specific logic for SWIFT
```

Without this pattern you'd have ugly if/else:

```java
// ❌ without strategy pattern
if (channel == INTERNAL) { ...internal logic... }
else if (channel == SWIFT) { ...swift logic... }
else if (channel == ACH) { ...ach logic... }
// add new channel? edit this class. violates Open/Closed Principle
```

With strategy pattern:

```java
// ✅ with strategy pattern
channelStrategies.get(channel).execute(...)
// add new channel? just add a new @Component. touch nothing else.
```

---

### Summary

| Concept Used          | Where                               | Why                              |
| --------------------- | ----------------------------------- | -------------------------------- |
| Strategy Pattern      | `Map<ChannelType, Strategy>`        | Different logic per channel      |
| Spring auto-injection | `List<FundTransferChannelStrategy>` | Spring finds all implementations |
| Fail-fast             | duplicate merge function            | Catch config errors at startup   |
| Immutable map         | `toUnmodifiableMap`                 | Prevent runtime tampering        |
| O(1) lookup           | `map.get(channelType)`              | Efficient, clean dispatch        |