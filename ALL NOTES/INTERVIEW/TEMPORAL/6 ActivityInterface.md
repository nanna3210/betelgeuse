---
notion_page_id: 3f5db6aa-17a8-8114-97f4-ceca9a6dde3c
---
Good—this is a very natural doubt, and the reason is actually simple once you see what Temporal is trying to do.

---

When you write:

```java
@ActivityInterface
public interface TravelActivites {
```

you are not adding logic. You are **telling Temporal what this interface represents**.

Think of it like this.

You already have:

- a workflow (which is the brain)
    
- activities (which are the actual work)
    

Now Temporal needs to understand:

> “Which methods in your code are real-world work that should be executed as activities?”

Because not every Java method is an activity.

---

So when you add `@ActivityInterface`, you are basically saying:

> “Hey Temporal, this interface defines activity methods.  
> Whenever the workflow calls these methods, treat them as activity executions.”

---

Now let’s connect it to what actually happens.

Inside your workflow, you wrote:

```java
TravelActivites travelActivites =
    Workflow.newActivityStub(TravelActivites.class, options);
```

At this moment, Temporal looks at:

```java
TravelActivites.class
```

and asks:

> “Is this a valid activity interface?”

It checks for `@ActivityInterface`.

If it’s there, Temporal understands:

- these methods should not run locally
    
- they should be sent to a worker
    
- they should be executed with retries, timeouts, etc.
    

---

If you **remove the annotation**, two things can happen:

- Temporal may throw an error
    
- or it won’t treat it correctly as an activity contract
    

So the annotation is not decoration—it is **metadata for the framework**.

---

Think of a very simple analogy.

You have a form, and you label a section:

> “Billing Address”

Now the system knows how to treat that section.

Without the label, it’s just random fields.

Similarly:

- without `@ActivityInterface` → just a normal Java interface
    
- with `@ActivityInterface` → “this is a contract for remote executable work”
    

---

Also notice something important.

You didn’t annotate the implementation:

```java
public class TravelActivitiesImpl implements TravelActivites
```

That’s because Temporal uses the **interface as the contract**, not the class.

The worker registers the implementation:

```java
worker.registerActivitiesImplementations(new TravelActivitiesImpl());
```

So the mapping becomes:

```text
Workflow calls → TravelActivites (interface)
Temporal routes → TravelActivitiesImpl (implementation)
```

---

So if I say it in one clean sentence:

> `@ActivityInterface` tells Temporal that this interface defines activity methods that should be executed by workers, not as normal local method calls.

---

If you want, next I can explain **why Workflow uses `@WorkflowInterface` but activities use a different execution model**—that difference is very important and often misunderstood.