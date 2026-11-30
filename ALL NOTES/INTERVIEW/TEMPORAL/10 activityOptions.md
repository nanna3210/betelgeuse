---
notion_page_id: 3f5db6aa-17a8-818d-90a2-e834d08f332b
---
**Good question—and this is exactly where your understanding becomes practical.

Right now you created **one `ActivityOptions`** and used it for all activity calls.  
So both `bookFlight` and `bookHotel` are sharing the same retry config.

But what you want is:

> “Flight → retry 5 times  
> Hotel → retry 7 times”

That means you need **different options for each call**.

---

## 🧠 Think of it simply

When you create:

```java
ActivityOptions options = ...
```

you are saying:

> “Every activity using this stub will follow these rules”

So if you want different behavior, you need **different stubs**.

---

## ✅ How to do it properly

Create **separate ActivityOptions + stubs**

```java
// Flight retry = 5
ActivityOptions flightOptions = ActivityOptions.newBuilder()
        .setStartToCloseTimeout(Duration.ofSeconds(5))
        .setRetryOptions(
                RetryOptions.newBuilder()
                        .setMaximumAttempts(5)
                        .build()
        )
        .build();

// Hotel retry = 7
ActivityOptions hotelOptions = ActivityOptions.newBuilder()
        .setStartToCloseTimeout(Duration.ofSeconds(5))
        .setRetryOptions(
                RetryOptions.newBuilder()
                        .setMaximumAttempts(7)
                        .build()
        )
        .build();
```

---

### 🔁 Create separate stubs

```java
TravelActivites flightActivity =
        Workflow.newActivityStub(TravelActivites.class, flightOptions);

TravelActivites hotelActivity =
        Workflow.newActivityStub(TravelActivites.class, hotelOptions);
```

---

### 🚀 Use them

```java
// Flight
flightActivity.bookFlight(travelRequest);
saga.addCompensation(() -> flightActivity.cancelFlight(travelRequest));

// Hotel
hotelActivity.bookHotel(travelRequest);
saga.addCompensation(() -> hotelActivity.cancelHotel(travelRequest));
```

---

## 🧠 Why this works

Each stub is like saying:

> “Call this activity with THESE rules”

So now:

- flightActivity → 5 retries
    
- hotelActivity → 7 retries
    

---

## ⚠️ Important insight

Retry is applied **per activity invocation**, not globally.

So Temporal treats each call independently:

```text
bookFlight → retry max 5
bookHotel → retry max 7
```

---

## 💡 Cleaner pattern (optional)

If you want cleaner code, you can create helper methods:

```java
private TravelActivites getActivity(int retries) {
    ActivityOptions options = ActivityOptions.newBuilder()
            .setStartToCloseTimeout(Duration.ofSeconds(5))
            .setRetryOptions(
                    RetryOptions.newBuilder()
                            .setMaximumAttempts(retries)
                            .build()
            )
            .build();

    return Workflow.newActivityStub(TravelActivites.class, options);
}
```

Then:

```java
getActivity(5).bookFlight(travelRequest);
getActivity(7).bookHotel(travelRequest);
```

---

## 🎯 Final understanding

> Retry behavior in Temporal is configured via `ActivityOptions`, and different retry strategies require separate activity stubs.

---

If you want next, I can show you:

👉 how retry actually behaves in UI (attempts, backoff, failure timeline)

That will make it **visually clear** 🔥**