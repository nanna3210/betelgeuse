---
notion_page_id: 3f5db6aa-17a8-8183-85b1-c9444041e690
---
Excellent. This chapter is where JVM knowledge becomes useful in real life.

Up until now we've learned:

```text
Heap
Stack
GC
G1 GC
Memory Leaks
OOM Errors
```

But imagine your Spring Boot application suddenly becomes slow.

How do you investigate?

You can't ask the JVM:

> "Hey JVM, what's wrong?"

Instead, you use diagnostic tools.

---

# Chapter 13 — JVM Monitoring & Troubleshooting Tools

## The Doctor's Toolkit For JVM

Think of a JVM as a patient.

When a patient is sick, doctors use:

```text
X-Ray
MRI
Blood Test
ECG
```

Similarly, JVM engineers use:

```text
jps
jcmd
jstat
jmap
jstack
VisualVM
JMC
```

Each tool reveals a different part of the JVM.

---

# The Troubleshooting Flow

When something goes wrong:

```mermaid
flowchart TD

Problem

--> HighCPU

--> HighMemory

--> SlowAPI

--> Crash

HighCPU --> jstack

HighMemory --> jmap

SlowAPI --> jcmd

Crash --> HeapDump
```

---

# Tool 1 — jps

## What Is It?

Think of it as:

```text
Task Manager For JVM Processes
```

---

## Command

```bash
jps
```

Example:

```text
12345 BookingService

23456 PaymentService

34567 EurekaServer
```

---

## What Does It Mean?

```text
12345
```

is the JVM Process ID (PID).

You'll use this PID with almost every other tool.

---

## Real Example

Suppose you're running:

```bash
java -jar booking-service.jar
```

Find PID:

```bash
jps
```

Output:

```text
4567 BookingService
```

Now:

```text
4567
```

becomes your target process.

---

# Tool 2 — jcmd

This is the Swiss Army Knife of JVM troubleshooting.

---

## Command

```bash
jcmd 4567 help
```

Shows available diagnostic commands.

---

## JVM Information

```bash
jcmd 4567 VM.version
```

Output:

```text
Java Version

JVM Version

Vendor
```

---

## Heap Information

```bash
jcmd 4567 GC.heap_info
```

Output:

```text
Heap Size

Young Generation

Old Generation

Region Counts
```

---

Think of it as:

```text
Quick JVM Health Check
```

---

# Tool 3 — jstat

Used mainly for:

```text
Garbage Collection Monitoring
```

---

## Command

```bash
jstat -gc 4567
```

Example Output:

```text
S0C  S1C  EC   OC

512  512  4096 8192
```

Looks scary initially.

Let's simplify.

---

## What jstat Shows

```text
S0 -> Survivor Space 0

S1 -> Survivor Space 1

E  -> Eden

O  -> Old Generation
```

---

## Real Use Case

Imagine memory usage keeps growing.

Run:

```bash
jstat -gc 4567 1000
```

Every second JVM reports GC activity.

---

Observation:

```text
Old Gen

60%

65%

70%

80%

90%

95%
```

This immediately indicates:

```text
Possible Memory Leak
```

---

# Tool 4 — jmap

One of the most important JVM tools.

---

# What Does jmap Do?

It helps inspect memory.

Think:

```text
Take A Picture Of Heap
```

---

## Heap Summary

```bash
jmap -heap 4567
```

Shows:

```text
Heap Configuration

Young Gen

Old Gen

GC Information
```

---

# Heap Dump

Most important command:

```bash
jmap -dump:live,file=heap.hprof 4567
```

Creates:

```text
heap.hprof
```

This file is a snapshot of Heap Memory.

---

# Visualizing Heap Dump

```text
Heap Snapshot

ArrayList
 |
 +--> User1
 |
 +--> User2
 |
 +--> User3
```

Everything currently alive gets recorded.

---

# Why Heap Dumps Matter

Imagine:

```text
Heap = 8 GB

Memory Usage = 7.9 GB
```

Application crashes.

Heap dump reveals:

```text
ArrayList

8 Million Objects
```

Root cause found.

---

# Tool 5 — jstack

This tool solves:

```text
Thread Problems
```

---

## Command

```bash
jstack 4567
```

---

# What Is A Thread Dump?

Imagine:

```text
Thread-1

Thread-2

Thread-3

Thread-4
```

A thread dump shows:

```text
What Every Thread Is Doing Right Now
```

---

# Example

```java
synchronized(lock) {

}
```

Thread A:

```text
Owns Lock
```

Thread B:

```text
Waiting
```

Thread C:

```text
Waiting
```

---

jstack reveals:

```text
Thread B waiting for lock

Thread C waiting for lock
```

---

# Deadlock Detection

Suppose:

Thread A:

```text
Lock1

Waiting For Lock2
```

Thread B:

```text
Lock2

Waiting For Lock1
```

---

Visualization

```mermaid
flowchart LR

ThreadA --> Lock1

ThreadA --> WaitLock2

ThreadB --> Lock2

ThreadB --> WaitLock1
```

---

Nobody can proceed.

Deadlock.

---

jstack detects this automatically.

Output:

```text
Found one Java-level deadlock
```

Very useful in interviews and production.

---

# VisualVM

CLI tools are powerful.

But sometimes you want visuals.

---

## What Is VisualVM?

A graphical JVM monitoring tool.

Shows:

```text
Heap Usage

CPU Usage

Thread Count

GC Activity
```

in real time.

---

Visualization

```text
Heap

4GB |      /\
    |     /  \
    |    /    \
0GB +-------------
```

You can literally watch memory rise and fall.

---

# Real Use Case

Suppose:

```text
Heap

1GB

2GB

3GB

4GB
```

and never drops.

VisualVM immediately suggests:

```text
Memory Leak
```

---

# Java Mission Control (JMC)

This is what many JVM experts use.

---

Think:

```text
VisualVM++

Enterprise Edition
```

---

# JMC Uses Flight Recorder

Java Flight Recorder (JFR) records:

```text
GC Events

Thread Events

CPU Events

Memory Events

Class Loading Events
```

with very low overhead.

---

## Start Recording

```bash
jcmd 4567 JFR.start
```

---

Later:

```bash
jcmd 4567 JFR.dump
```

Open file in JMC.

---

# Why JMC Is Amazing

You can answer:

```text
Why did CPU spike?

Why did GC pause?

Which method allocated most memory?

Which thread consumed CPU?
```

all from one recording.

---

# Real Production Investigation

Suppose:

```text
API Suddenly Slow
```

---

Step 1

Find process:

```bash
jps
```

---

Step 2

Check heap:

```bash
jcmd PID GC.heap_info
```

---

Step 3

Monitor GC:

```bash
jstat -gc PID
```

---

Step 4

Capture thread dump:

```bash
jstack PID
```

---

Step 5

If memory leak suspected:

```bash
jmap -dump
```

---

Step 6

Analyze dump in:

```text
MAT
VisualVM
JMC
```

---

# Spring Boot Example

Suppose:

```text
Booking Service

Response Time:
50ms
```

Suddenly:

```text
2 seconds
```

---

Investigation:

```bash
jstat -gc PID
```

shows:

```text
Full GC Every Few Seconds
```

---

Then:

```bash
jmap -dump
```

reveals:

```text
ConcurrentHashMap

3 Million Users
```

---

Root Cause:

```java
Cache Never Evicted
```

---

Fix:

```java
Caffeine Cache

TTL

Maximum Size
```

Problem solved.

---

# JVM Tools Cheat Sheet

|Tool|Purpose|
|---|---|
|jps|Find JVM Processes|
|jcmd|General JVM Diagnostics|
|jstat|GC Statistics|
|jmap|Heap Analysis|
|jstack|Thread Analysis|
|VisualVM|Visual Monitoring|
|JMC|Advanced Production Analysis|

---

# Most Important Commands To Memorize

```bash
jps
```

Find JVM processes.

---

```bash
jcmd <pid> GC.heap_info
```

Heap information.

---

```bash
jstat -gc <pid>
```

GC monitoring.

---

```bash
jstack <pid>
```

Thread dump.

---

```bash
jmap -dump:live,file=heap.hprof <pid>
```

Heap dump.

---

# Interview Questions

### Which tool captures a heap dump?

```bash
jmap
```

---

### Which tool captures a thread dump?

```bash
jstack
```

---

### Which tool shows GC statistics?

```bash
jstat
```

---

### Which tool lists running JVMs?

```bash
jps
```

---

### What is JFR?

Java Flight Recorder records JVM events with very low overhead.

---

### Difference between Heap Dump and Thread Dump?

|Heap Dump|Thread Dump|
|---|---|
|Memory Snapshot|Thread Snapshot|
|Used for leaks|Used for deadlocks/high CPU|
|Created by jmap|Created by jstack|

---

# Where We Go Next

You've now learned:

✅ JVM Architecture  
✅ Heap  
✅ Stack  
✅ GC Algorithms  
✅ G1 GC  
✅ Memory Leaks  
✅ OutOfMemoryError  
✅ JVM Monitoring Tools

The next chapter is where senior engineers spend a lot of time:

# Chapter 14 — JVM Tuning & GC Tuning

We'll learn:

- `-Xms`
    
- `-Xmx`
    
- `-XX:MaxGCPauseMillis`
    
- `-XX:+UseG1GC`
    
- Metaspace tuning
    
- Thread stack tuning
    
- Production tuning strategy
    
- Kubernetes & Docker JVM memory tuning
    

This is the chapter that connects JVM internals to real production deployments.