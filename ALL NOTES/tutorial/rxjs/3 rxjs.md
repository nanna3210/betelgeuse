RxJS stands for **Reactive Extensions for JavaScript** — it's a library for working with **asynchronous data streams**. Angular uses it heavily under the hood, so understanding it makes Angular click.

Let me break it down visually first, then explain the core concepts:Here's the full breakdown in plain language:

![rxjs_core_concepts.svg](.assets/obsidian-1796022676920/tutorial-rxjs_core_concepts.svg)
```html

```

**The core idea** — instead of asking for data once and getting it back, you _subscribe to a stream_ that can emit values over time. Think of it like a YouTube subscription — you don't ask for each video, they come to you.

**The 4 pieces you must know:**

**1. Observable** — the stream itself. It's lazy — nothing happens until someone subscribes. Examples: a button click stream, an HTTP response, a WebSocket feed, a timer.

**2. Operators** — functions you chain inside `pipe()` to transform the stream. The most common ones in Angular are `map` (transform a value), `filter` (skip values you don't want), `switchMap` (cancel old requests and switch to new ones — huge for search boxes), `debounceTime` (wait before firing — great for type-ahead search), and `takeUntil` (auto-unsubscribe to prevent memory leaks).

**3. subscribe()** — this is where you actually _receive_ the data. It takes three callbacks: `next` (got a value), `error` (something went wrong), and `complete` (stream is done).

**4. Subject** — like an Observable, but you can also push values into it manually. Angular services use these to share state across components.

**A concrete Angular example:**

```typescript
// In a service — fetching users
getUsers() {
  return this.http.get('/api/users'); // returns an Observable
}

// In a component
this.userService.getUsers().pipe(
  map(users => users.filter(u => u.active)), // transform
  catchError(err => of([]))                  // handle error
).subscribe(users => {
  this.users = users; // update the view
});
```

**The async pipe trick** — in templates you can skip `subscribe()` entirely:

```html
<div *ngFor="let user of users$ | async">{{ user.name }}</div>
```

Angular auto-subscribes and auto-unsubscribes for you. This is the preferred pattern.

**The biggest gotcha for beginners** — you must unsubscribe or you get memory leaks. The cleanest ways: use `takeUntilDestroyed()` (Angular 16+), the `async` pipe in templates, or `take(1)` if you only need one value.

Click any box in the diagram above to go deeper on any concept — happy to show you a working Angular example of whatever trips you up most!