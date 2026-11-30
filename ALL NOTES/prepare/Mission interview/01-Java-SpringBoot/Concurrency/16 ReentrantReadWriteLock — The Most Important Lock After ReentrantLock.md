---
notion_page_id: 3f5db6aa-17a8-8132-88cf-cb1625f627e8
---
# ReentrantReadWriteLock — The Most Important Lock After ReentrantLock
Before learning it, let's understand the problem.
---
# The Problem with ReentrantLock
Imagine a cache:
```java
Map<Integer, String> users = new HashMap<>();
```
100 threads are doing:
```java
getUser()
```
Only 1 thread occasionally does:
```java
addUser()
```
---
Using ReentrantLock:
```java
lock.lock();
try {
    getUser();
} finally {
    lock.unlock();
}
```
Even readers block each other.
---
## Situation
```text
T1 Reading
T2 Reading
T3 Reading
T4 Reading
```
With ReentrantLock:
```text
T1 allowed
T2 waiting
T3 waiting
T4 waiting
```
Waste of performance.
---
# Solution
Use:
```java
ReentrantReadWriteLock
```
It separates:
```text
READ LOCK
WRITE LOCK
```
---
# Real-Life Example
Think of a library.
### Readers
People reading books.
```text
100 people can read simultaneously.
```
No problem.
---
### Writer
Librarian updating a book.
```text
Nobody can read while update happens.
```
---
Diagram
```mermaid
flowchart LR
Readers --> ReadLock
Readers2 --> ReadLock
Readers3 --> ReadLock
Writer --> WriteLock
```
---
# Architecture
```java
ReentrantReadWriteLock rwLock =
        new ReentrantReadWriteLock();
```
Provides:
```java
ReadLock readLock =
        rwLock.readLock();
WriteLock writeLock =
        rwLock.writeLock();
```
---
Diagram
```mermaid
classDiagram
class ReentrantReadWriteLock
class ReadLock
class WriteLock
ReentrantReadWriteLock --> ReadLock
ReentrantReadWriteLock --> WriteLock
```
---
# Rule 1
Multiple Readers Allowed
```text
Reader + Reader + Reader
Allowed
```
---
Diagram
```mermaid
flowchart LR
T1 --> ReadLock
T2 --> ReadLock
T3 --> ReadLock
```
All can enter.
---
# Rule 2
Writer Requires Exclusivity
```text
Writer + Writer
Not Allowed
```
---
Diagram
```mermaid
flowchart LR
Writer1 --> WriteLock
Writer2 --> WAIT
```
---
# Rule 3
Reader and Writer Together?
```text
Reader + Writer
Not Allowed
```
---
Diagram
```mermaid
flowchart LR
Reader --> ReadLock
Writer --> WAIT
```
---
# Example
## Shared Cache
```java
import java.util.*;
import java.util.concurrent.locks.*;
class UserCache {
    private final Map<Integer,String> users =
            new HashMap<>();
    private final ReentrantReadWriteLock rwLock =
            new ReentrantReadWriteLock();
    private final Lock readLock =
            rwLock.readLock();
    private final Lock writeLock =
            rwLock.writeLock();
    public String getUser(int id) {
        readLock.lock();
        try {
            return users.get(id);
        } finally {
            readLock.unlock();
        }
    }
    public void addUser(
            int id,
            String name) {
        writeLock.lock();
        try {
            users.put(id,name);
        } finally {
            writeLock.unlock();
        }
    }
}
```
---
# What Happens Internally?
Suppose:
```text
T1 reading
T2 reading
T3 reading
```
All succeed.
---
Internal state:
```text
readers = 3
writers = 0
```
---
Diagram
```mermaid
flowchart LR
T1 --> Read
T2 --> Read
T3 --> Read
```
---
Now:
```text
T4 writing
```
Cannot proceed.
Must wait.
---
Diagram
```mermaid
flowchart LR
T1 --> Read
T2 --> Read
T3 --> Read
T4 --> WAIT
```
---
# AQS State Representation
This is a favorite interview question.
Unlike ReentrantLock:
```text
state = holdCount
```
ReadWriteLock uses:
```text
32-bit Integer
```
Split into two parts.
---
```text
| 16 bits | 16 bits |
 Writers   Readers
```
---
Example:
```text
state
0002 0005
```
Means:
```text
2 writers
5 readers
```
(Conceptually)
---
Diagram
```text
31                     16 15                    0
+-----------------------+-----------------------+
|    Read Count         |   Write Count         |
+-----------------------+-----------------------+
```
---
# Read Lock Flow
Thread arrives:
```java
readLock.lock();
```
Check:
```text
Any active writer?
```
---
No?
```text
Increment read count
```
Proceed.
---
Diagram
```mermaid
flowchart TD
ReadLock
ReadLock --> WriterActive?
WriterActive? -->|No| Enter
WriterActive? -->|Yes| Wait
```
---
# Write Lock Flow
Thread arrives:
```java
writeLock.lock();
```
Check:
```text
Readers present?
```
or
```text
Writer present?
```
---
If yes:
```text
WAIT
```
---
Diagram
```mermaid
flowchart TD
WriteLock
WriteLock --> Readers?
Readers? -->|Yes| Wait
Readers? -->|No| Enter
```
---
# Reentrancy
Just like ReentrantLock.
Same writer can re-enter.
---
Example
```java
writeLock.lock();
methodA();
```
---
Inside:
```java
writeLock.lock();
```
Allowed.
---
Internal:
```text
write count
1
2
3
```
---
Diagram
```mermaid
flowchart LR
1 --> 2 --> 3
```
---
# Lock Downgrading
Interview favorite.
Allowed:
```text
WRITE
 ↓
READ
```
---
Example
```java
writeLock.lock();
try {
    updateCache();
    readLock.lock();
} finally {
    writeLock.unlock();
}
```
Now thread still holds:
```text
READ LOCK
```
---
Diagram
```mermaid
flowchart LR
WriteLock --> ReadLock
```
Allowed.
---
# Lock Upgrading
Not allowed.
---
Example
```java
readLock.lock();
writeLock.lock();
```
Danger.
May deadlock.
---
Diagram
```mermaid
flowchart LR
ReadLock --> WriteLock
WriteLock --> DEADLOCK
```
---
Why?
Imagine:
```text
T1 read lock
T2 read lock
```
Now both request:
```text
write lock
```
Both wait forever.
---
# Fair vs Unfair
Like ReentrantLock.
---
Unfair (default)
```java
new ReentrantReadWriteLock()
```
Higher throughput.
---
Fair
```java
new ReentrantReadWriteLock(true)
```
FIFO ordering.
---
# Performance Comparison
Suppose:
```text
100 Readers
1 Writer
```
---
ReentrantLock
```text
One at a time
```
---
ReadWriteLock
```text
100 readers together
```
Huge performance gain.
---
Diagram
```mermaid
flowchart LR
Readers --> ReadLock
Readers2 --> ReadLock
Readers3 --> ReadLock
Readers4 --> ReadLock
```
---
# When Should You Use It?
Good:
```text
Read-heavy systems
```
Examples:
- Cache
- Configuration data
- Product catalog
- User profile cache
- Reference data
---
Bad:
```text
Write-heavy systems
```
Because writers constantly block readers.
---
# ReentrantLock vs ReentrantReadWriteLock
|Feature|ReentrantLock|ReadWriteLock|
|---|---|---|
|Readers Together|❌|✅|
|Writers Together|❌|❌|
|Simpler|✅|❌|
|Read Heavy Workloads|❌|✅|
|Write Heavy Workloads|✅|Often Better|
---
# Interview-Ready Answer
**ReentrantReadWriteLock is a lock implementation that supports two modes: shared read access and exclusive write access. Multiple threads can hold the read lock simultaneously as long as no thread holds the write lock. The write lock is exclusive and blocks both readers and writers. It is reentrant, supports fairness policies, and is most useful for read-heavy workloads such as caches and configuration stores.**
---
# Common & Tricky Interview Questions
### Can multiple readers acquire the lock simultaneously?
✅ Yes.
---
### Can multiple writers acquire the lock simultaneously?
❌ No.
---
### Can a reader and writer hold the lock together?
❌ No.
---
### Is lock downgrading allowed?
✅ Yes.
```java
writeLock -> readLock
```
---
### Is lock upgrading allowed?
❌ No.
```java
readLock -> writeLock
```
May deadlock.
---
### When is ReentrantReadWriteLock better than ReentrantLock?
When reads greatly outnumber writes (for example, 95% reads and 5% writes).
---
## Next Step: StampedLock
Java 8 introduced **StampedLock**, which can outperform ReentrantReadWriteLock using **Optimistic Reads**.
Typical interview progression:
```text
ReentrantLock
      ↓
ReadWriteLock
      ↓
StampedLock
      ↓
Optimistic Locking
```
And many senior interviewers ask:
> "Why was StampedLock introduced if ReadWriteLock already exists?"
That's where the really interesting concurrency discussions begin.