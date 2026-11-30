---
notion_page_id: 3f5db6aa-17a8-819f-9e32-fc8986825016
---
Perfect! Let’s dive into the **Composite Design Pattern** 👌

---

# 🌳 Composite Design Pattern

## 🎯 Intent

The **Composite Pattern** is a **structural design pattern** that lets you treat **a group of objects** and **a single object** in the same way.

- It’s used to represent **hierarchical tree structures**.
    
- Example: A **file system** where _files_ and _folders_ are treated uniformly.
    

---

## ⚠️ Problem

Without Composite:

- You need to write separate logic for a single object (`File`) and for a container (`Folder`).
    
- If you want to calculate total size:
    
    - If it’s a file → return its size.
        
    - If it’s a folder → iterate over each item (files + subfolders).
        
    - The client needs to know the difference.
        

👉 Client code becomes messy with `if-else` checks.

---

## ✅ Solution with Composite

- Define a **common interface** (`FileSystemComponent`).
    
- `File` (leaf) and `Folder` (composite) both implement this interface.
    
- Client works with `FileSystemComponent` without caring whether it’s a `File` or a `Folder`.
    

---

## 🏗️ UML Structure

```
                FileSystemComponent (interface)
                         |
         ---------------------------------------
         |                                     |
       File (Leaf)                         Folder (Composite)
```

---

## 🔑 Example – File System

### Step 1: Component Interface

```java
public interface FileSystemComponent {
    void showDetails();  // common operation
}
```

---

### Step 2: Leaf Class (File)

```java
public class FileLeaf implements FileSystemComponent {
    private String name;

    public FileLeaf(String name) {
        this.name = name;
    }

    @Override
    public void showDetails() {
        System.out.println("File: " + name);
    }
}
```

---

### Step 3: Composite Class (Folder)

```java
import java.util.ArrayList;
import java.util.List;

public class FolderComposite implements FileSystemComponent {
    private String name;
    private List<FileSystemComponent> children = new ArrayList<>();

    public FolderComposite(String name) {
        this.name = name;
    }

    public void add(FileSystemComponent component) {
        children.add(component);
    }

    public void remove(FileSystemComponent component) {
        children.remove(component);
    }

    @Override
    public void showDetails() {
        System.out.println("Folder: " + name);
        for (FileSystemComponent component : children) {
            component.showDetails(); // recursive call
        }
    }
}
```

---

### Step 4: Client Code

```java
public class CompositePatternDemo {
    public static void main(String[] args) {
        FileSystemComponent file1 = new FileLeaf("readme.txt");
        FileSystemComponent file2 = new FileLeaf("design.pdf");
        FileSystemComponent file3 = new FileLeaf("photo.jpg");

        FolderComposite folder1 = new FolderComposite("Documents");
        folder1.add(file1);
        folder1.add(file2);

        FolderComposite folder2 = new FolderComposite("Pictures");
        folder2.add(file3);

        FolderComposite rootFolder = new FolderComposite("Root");
        rootFolder.add(folder1);
        rootFolder.add(folder2);

        // Client treats everything as FileSystemComponent
        rootFolder.showDetails();
    }
}
```

---

### 🖨️ Output

```
Folder: Root
Folder: Documents
File: readme.txt
File: design.pdf
Folder: Pictures
File: photo.jpg
```

---

## 🔑 Key Takeaways

1. **Leaf** → represents individual objects (`File`).
    
2. **Composite** → represents containers that hold children (`Folder`).
    
3. **Uniformity** → client doesn’t care whether it’s a file or folder, just calls `showDetails()`.
    
4. **Recursive structure** → Composite calls `showDetails()` on children, naturally traversing the tree.
    

---

👉 Classic real-world examples of **Composite Pattern**:

- **File system** (folders & files).
    
- **Company hierarchy** (employees, managers).
    
- **GUI frameworks** (buttons, panels, windows).
    
- **Menus** (menu items, submenus).
    

---

Do you want me to show you a **Spring Boot example** (say, a company employee hierarchy stored in DB with JPA) using Composite Pattern?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

