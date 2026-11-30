---
notion_page_id: 3f5db6aa-17a8-810a-b319-e278dd90e6bd
---
Perfect—here are **all three diagrams**, written in **ultra-safe Mermaid syntax** (no special chars, no IDs, simple labels) so they work in most environments 👇

---

# 🔁 1. Full Angular Lifecycle (All Hooks)


```mermaid
sequenceDiagram
    participant Angular
    participant Component
    participant DOM

    Angular->>Component: constructor

    Angular->>Component: set input properties
    Angular->>Component: ngOnChanges
    Angular->>Component: ngOnInit

    loop First Change Detection Cycle
        Angular->>Component: ngDoCheck
        Angular->>Component: ngAfterContentInit
        Angular->>Component: ngAfterContentChecked
        Angular->>DOM: render template
        Angular->>Component: ngAfterViewInit
        Angular->>Component: ngAfterViewChecked
    end

    Note over Angular,Component: Subsequent Updates

    Angular->>Component: ngOnChanges (if input changes)
    Angular->>Component: ngDoCheck
    Angular->>DOM: update DOM
    Angular->>Component: ngAfterContentChecked
    Angular->>Component: ngAfterViewChecked

    Note over Angular,Component: Component Destroy

    Angular->>Component: ngOnDestroy
```
```
````

---

# 🧠 2. Change Detection Visual

```mermaid  
flowchart TD  
A[User event or async task] --> B[Angular triggered]  
B --> C[Start change detection]  
C --> D[ngDoCheck]  
D --> E[Check bindings]  
E --> F{Data changed}  
F -- Yes --> G[Update DOM]  
F -- No --> H[No DOM update]  
G --> I[ngAfterContentChecked]  
H --> I  
I --> J[ngAfterViewChecked]  
```



```mermaid
sequenceDiagram
    participant Event
    participant Angular
    participant Component
    participant DOM

    Event->>Angular: click or async
    Angular->>Angular: start change detection
    Angular->>Component: ngDoCheck
    Angular->>Component: evaluate bindings
    Angular->>DOM: update if needed
    Angular->>Component: ngAfterContentChecked
    Angular->>Component: ngAfterViewChecked
```
```

---

# ⚡ 3. Signals + Render Flow (Modern Angular)


```mermaid
sequenceDiagram
    participant Signal
    participant Angular
    participant Component
    participant DOM

    Signal->>Angular: value updated
    Angular->>Component: mark dirty
    Angular->>Angular: schedule render
    Angular->>Component: run change detection
    Angular->>DOM: update affected UI
    DOM-->>Angular: render complete
    Angular->>Component: afterRender
```
```
````

---

# 🧠 How to Remember (Very Important)

## Lifecycle

```text
Create → Init → Check → Render → Destroy
```

## Change Detection

```text
Event → Check → Update DOM
```

## Signals Flow

```text
Signal → Render → afterRender
```

---

# ⚠️ If STILL not rendering

Then your platform doesn’t support Mermaid.

👉 Tell me where you're running it, and I’ll:

- Fix it for that tool
    
- OR convert these into **images (100% works)**
    

---

If you want next level 🚀  
I can combine all 3 into **one master diagram (interview killer)**