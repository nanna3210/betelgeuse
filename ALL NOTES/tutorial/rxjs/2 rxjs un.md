---
notion_page_id: 3f5db6aa-17a8-81fe-96c0-f5c4f562f213
---
Great question. When you use the `new Observable()` constructor, the argument you pass in is technically a function called the **"setup" or "subscribe" function**.

That function itself takes one argument: the **Subscriber** (often referred to as an observer).

### The Subscriber Data Type

In RxJS, the **Subscriber** is a specialized object that implements the **Observer interface**. It is essentially the "megaphone" that the Observable uses to talk to the code that is listening.

It has three primary methods:

1. **`next(value)`**: Sends a value (like a number or string) to the observer.
    
2. **`error(err)`**: Sends a JavaScript error or exception. This also kills the stream.
    
3. **`complete()`**: Sends a notification that no more data is coming. This also kills the stream.
    

---

### The Visual Breakdown

Think of the Observable constructor like a **faucet**. The "Subscriber" is the **water pressure** moving through it.

### What does the code look like?

If you were to look at the TypeScript definition, it looks roughly like this:

TypeScript

```
// The 'subscriber' parameter is of type Subscriber<T>
const obs$ = new Observable((subscriber: Subscriber<number>) => {
  subscriber.next(1);     // Pushes data
  subscriber.complete(); // Closes the stream
});
```

### Key Rules of the Subscriber

- **Once you call `complete()` or `error()`, you cannot call `next()` again.** The Subscriber effectively "unplugs" itself to prevent memory leaks.
    
- **It is Lazy:** The code inside the constructor **does not run** until you call `obs$.subscribe()`.
    
- **One-to-One:** Every time someone calls `.subscribe()`, a _new_ Subscriber object is created and the constructor function runs again from the start.
    

Does it make sense why we call it a "stream" now? It's literally a series of `next()` calls over time until a `complete()` or `error()` signal is sent.