---
notion_page_id: 3f5db6aa-17a8-8153-afe0-c983af9aa2a7
---
# Java I/O - Complete Tutorial

Java I/O (Input/Output) is used to process input and produce output. This tutorial covers everything from basics to advanced concepts with visual explanations.

---

## Table of Contents
1. [What is Java I/O?](#what-is-java-io)
2. [Core Concepts](#core-concepts)
3. [Stream Types](#stream-types)
4. [Byte Streams](#byte-streams)
5. [Character Streams](#character-streams)
6. [Buffered Streams](#buffered-streams)
7. [File Operations](#file-operations)
8. [NIO (New I/O)](#nio)
9. [Serialization](#serialization)
10. [Best Practices](#best-practices)

---

## 1. What is Java I/O?

Java I/O is a collection of classes that handle **reading from** and **writing to** various sources:
- Files
- Network sockets
- Memory buffers
- Console/terminal
- Pipes between threads

### Visual: Data Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Source    │────▶│   Stream    │────▶│  Destination│
│ (File, Net) │     │ (Pipeline)  │     │ (File, Net) │
└─────────────┘     └─────────────┘     └─────────────┘
     Input               Flow              Output
```

---

## 2. Core Concepts

### What is a Stream?

A **stream** is a sequence of data flowing between a source and destination.

```
Think of it like a WATER PIPE:
┌──────────┐    ┌─────────────┐    ┌──────────┐
│  Source  │───▶│   Pipe      │───▶│  Sink    │
│  (Water) │    │ (Water flow)│    │ (Drain)  │
└──────────┘    └─────────────┘    └──────────┘

In Java:
┌──────────┐    ┌─────────────┐    ┌──────────┐
│  File    │───▶│ InputStream │───▶│  Program │
└──────────┘    └─────────────┘    └──────────┘
```

### Java I/O Hierarchy

```
java.lang.Object
    │
    ├── InputStream (byte-based input)
    │   ├── FileInputStream
    │   ├── ByteArrayInputStream
    │   ├── ObjectInputStream
    │   └── ...
    │
    ├── OutputStream (byte-based output)
    │   ├── FileOutputStream
    │   ├── ByteArrayOutputStream
    │   ├── ObjectOutputStream
    │   └── ...
    │
    ├── Reader (character-based input)
    │   ├── FileReader
    │   ├── CharArrayReader
    │   ├── BufferedReader
    │   └── ...
    │
    └── Writer (character-based output)
        ├── FileWriter
        ├── CharArrayWriter
        ├── BufferedWriter
        └── ...
```

---

## 3. Stream Types

### Byte Streams vs Character Streams

| Feature | Byte Streams | Character Streams |
|---------|--------------|-------------------|
| **Base Classes** | InputStream, OutputStream | Reader, Writer |
| **Data Type** | Bytes (8-bit) | Characters (16-bit Unicode) |
| **Best For** | Images, audio, binary files | Text files, strings |
| **Encoding** | No encoding | Handles character encoding |
| **Example** | FileInputStream | FileReader |

### Visual Comparison

```
Byte Stream (reads raw bytes):
File: [65][66][67][68] → bytes → [A][B][C][D]
      └───────────────────────┘
      Raw binary data

Character Stream (reads characters with encoding):
File: [65][66][67][68] → decoder → ['A']['B']['C']['D']
      └───────────────────────┘
      Handles Unicode, encoding
```

---

## 4. Byte Streams

### FileInputStream - Reading Bytes from a File

```java
import java.io.*;

public class ByteStreamExample {
    public static void main(String[] args) {
        // Reading a file byte by byte
        try (FileInputStream fis = new FileInputStream("input.txt")) {
            int data;
            
            // Read byte by byte
            while ((data = fis.read()) != -1) {
                System.out.print((char) data);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Visual: How FileInputStream Works

```
File: "Hello.txt" on disk
┌─────────────┐
│  H  e  l  l │  ← Physical file
│  o     W  o │
│  r  l  d    │
└─────────────┘
      │
      ▼
┌─────────────┐
│ FileInputStream │
│ Reads bytes one │
│ at a time      │
└─────────────┘
      │
      ▼
  [72][101][108]... (bytes)
      │
      ▼
   Your Program
```

### Reading Multiple Bytes at Once

```java
public class ReadBufferExample {
    public static void main(String[] args) {
        try (FileInputStream fis = new FileInputStream("largefile.txt")) {
            byte[] buffer = new byte[1024];  // 1KB buffer
            int bytesRead;
            
            // Read chunks
            while ((bytesRead = fis.read(buffer)) != -1) {
                System.out.println("Read " + bytesRead + " bytes");
                // Process buffer
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### FileOutputStream - Writing Bytes to a File

```java
public class WriteByteExample {
    public static void main(String[] args) {
        String data = "Hello World!";
        
        try (FileOutputStream fos = new FileOutputStream("output.txt")) {
            // Write bytes
            fos.write(data.getBytes());
            
            // Or write individual bytes
            fos.write(72);  // 'H'
            fos.write(101); // 'e'
            
            System.out.println("File written successfully!");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### ByteArrayInputStream - Reading from Memory

```java
public class ByteArrayExample {
    public static void main(String[] args) {
        byte[] data = {72, 101, 108, 108, 111};  // "Hello"
        
        // Read from byte array as if it were a file
        try (ByteArrayInputStream bais = new ByteArrayInputStream(data)) {
            int value;
            while ((value = bais.read()) != -1) {
                System.out.print((char) value);
            }
        }
    }
}
```

---

## 5. Character Streams

### FileReader - Reading Characters

```java
import java.io.*;

public class CharacterStreamExample {
    public static void main(String[] args) {
        try (FileReader fr = new FileReader("input.txt")) {
            int character;
            
            // Read character by character
            while ((character = fr.read()) != -1) {
                System.out.print((char) character);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Visual: FileReader vs FileInputStream

```
File: "Hello.txt" with UTF-8 encoding

FileInputStream (reads bytes):
┌─────────────────────────────┐
│ Bytes: 48 65 6C 6C 6F       │
│          (raw binary)       │
└─────────────────────────────┘
          │
          ▼
    No encoding handling
    Returns raw bytes

FileReader (reads characters):
┌─────────────────────────────┐
│ Bytes: 48 65 6C 6C 6F       │
└─────────────────────────────┘
          │
          ▼
    Decodes using charset
    Returns Unicode chars
    
    ['H']['e']['l']['l']['o']
```

### FileWriter - Writing Characters

```java
public class WriteCharsExample {
    public static void main(String[] args) {
        try (FileWriter fw = new FileWriter("output.txt")) {
            // Write strings
            fw.write("Hello World!");
            
            // Write characters
            fw.write('A');
            fw.write('B');
            
            // Write with newline
            fw.write("\nNew line!");
            
            System.out.println("File written!");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Reading with Specific Encoding

```java
public class EncodingExample {
    public static void main(String[] args) {
        // Read with UTF-8 encoding
        try (InputStreamReader isr = new InputStreamReader(
                new FileInputStream("utf8.txt"), StandardCharsets.UTF_8);
             BufferedReader br = new BufferedReader(isr)) {
            
            String line;
            while ((line = br.readLine()) != null) {
                System.out.println(line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

---

## 6. Buffered Streams

### Why Buffered Streams?

**Without buffering (unbuffered):**
```
Program → [1 byte] → Disk (SLOW!)
        → [1 byte] → Disk (SLOW!)
        → [1 byte] → Disk (SLOW!)
        → [1 byte] → Disk (SLOW!)

Each byte = separate disk access → VERY SLOW!
```

**With buffering:**
```
Program → [buffer: 8192 bytes] → Disk (FAST!)
         └───────────┘
         One disk access!
```

### Using BufferedReader

```java
public class BufferedReaderExample {
    public static void main(String[] args) {
        // Without buffering (inefficient)
        try (FileReader fr = new FileReader("large.txt")) {
            int c;
            while ((c = fr.read()) != -1) {
                // Process char - SLOW for large files
            }
        }
        
        // With buffering (efficient)
        try (BufferedReader br = new BufferedReader(
                new FileReader("large.txt"))) {
            String line;
            // Read line by line
            while ((line = br.readLine()) != null) {
                System.out.println(line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### BufferedInputStream and BufferedOutputStream

```java
public class BufferedStreamExample {
    public static void main(String[] args) {
        // Copy file with buffering
        try (BufferedInputStream bis = new BufferedInputStream(
                new FileInputStream("source.dat"));
             BufferedOutputStream bos = new BufferedOutputStream(
                new FileOutputStream("dest.dat"))) {
            
            byte[] buffer = new byte[8192];
            int bytesRead;
            
            while ((bytesRead = bis.read(buffer)) != -1) {
                bos.write(buffer, 0, bytesRead);
            }
            
            System.out.println("File copied!");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Performance Comparison

```java
public class PerformanceComparison {
    public static void main(String[] args) throws IOException {
        // Test 1: Without buffering
        long start = System.nanoTime();
        try (FileInputStream fis = new FileInputStream("large.dat")) {
            int data;
            while ((data = fis.read()) != -1) {
                // Process
            }
        }
        long time1 = System.nanoTime() - start;
        
        // Test 2: With buffering
        start = System.nanoTime();
        try (BufferedInputStream bis = new BufferedInputStream(
                new FileInputStream("large.dat"))) {
            int data;
            while ((data = bis.read()) != -1) {
                // Process
            }
        }
        long time2 = System.nanoTime() - start;
        
        System.out.println("Without buffer: " + time1 / 1_000_000 + " ms");
        System.out.println("With buffer: " + time2 / 1_000_000 + " ms");
        // Buffered version is typically 10-100x faster!
    }
}
```

---

## 7. File Operations

### Working with Files and Directories

```java
import java.io.*;

public class FileOperations {
    public static void main(String[] args) {
        // Create File object
        File file = new File("example.txt");
        File dir = new File("mydir");
        
        // Check if file exists
        System.out.println("Exists: " + file.exists());
        
        // Create directory
        if (!dir.exists()) {
            dir.mkdir();  // Single directory
            // dir.mkdirs(); // Creates parent directories too
        }
        
        // Create new file
        try {
            if (file.createNewFile()) {
                System.out.println("File created: " + file.getName());
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // File properties
        System.out.println("Name: " + file.getName());
        System.out.println("Path: " + file.getPath());
        System.out.println("Absolute path: " + file.getAbsolutePath());
        System.out.println("Size: " + file.length() + " bytes");
        System.out.println("Can read: " + file.canRead());
        System.out.println("Can write: " + file.canWrite());
        System.out.println("Is directory: " + file.isDirectory());
        System.out.println("Is file: " + file.isFile());
        
        // List files in directory
        File[] files = dir.listFiles();
        if (files != null) {
            for (File f : files) {
                System.out.println(f.getName());
            }
        }
        
        // Delete file
        if (file.delete()) {
            System.out.println("File deleted!");
        }
    }
}
```

### Reading/Writing Text Files (Simplified)

```java
public class TextFileReaderWriter {
    public static void main(String[] args) {
        // Write text to file
        try (BufferedWriter writer = new BufferedWriter(
                new FileWriter("data.txt"))) {
            writer.write("Line 1");
            writer.newLine();
            writer.write("Line 2");
            writer.newLine();
            writer.write("Line 3");
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Read text from file
        try (BufferedReader reader = new BufferedReader(
                new FileReader("data.txt"))) {
            String line;
            while ((line = reader.readLine()) != null) {
                System.out.println("Read: " + line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Reading CSV File

```java
public class CSVReader {
    public static void main(String[] args) {
        try (BufferedReader br = new BufferedReader(
                new FileReader("data.csv"))) {
            String line;
            
            // Read header
            String header = br.readLine();
            System.out.println("Header: " + header);
            
            // Read data
            while ((line = br.readLine()) != null) {
                String[] values = line.split(",");
                System.out.println("Name: " + values[0] + 
                                 ", Age: " + values[1] + 
                                 ", City: " + values[2]);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

---

## 8. NIO (New I/O)

### Introduction to NIO

**NIO (java.nio)** is Java's modern I/O API introduced in Java 1.4.

### Key NIO Concepts

```
Traditional I/O (Stream-based):
┌─────┐    ┌──────┐    ┌─────┐
│Byte │───▶│Stream│───▶│Byte │  (Sequential)
└─────┘    └──────┘    └─────┘

NIO (Buffer-based):
┌─────────────────────┐
│    Buffer           │
│ ┌──┬──┬──┬──┬──┬──┐│
│ │H │e │l │l │o │  ││  (Random access)
│ └──┴──┴──┴──┴──┴──┘│
└─────────────────────┘
```

### Using NIO Files API

```java
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.List;

public class NIOExample {
    public static void main(String[] args) {
        Path path = Paths.get("example.txt");
        
        // Write all lines
        List<String> lines = Arrays.asList("Line 1", "Line 2", "Line 3");
        try {
            Files.write(path, lines, StandardCharsets.UTF_8);
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Read all lines
        try {
            List<String> readLines = Files.readAllLines(path);
            readLines.forEach(System.out::println);
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Copy file
        try {
            Files.copy(path, Paths.get("backup.txt"), 
                      StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Move file
        try {
            Files.move(path, Paths.get("renamed.txt"),
                      StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Delete file
        try {
            Files.deleteIfExists(Paths.get("backup.txt"));
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

### Working with Paths

```java
public class PathExample {
    public static void main(String[] args) {
        // Create paths
        Path path1 = Paths.get("folder/file.txt");
        Path path2 = Paths.get("/absolute/path/file.txt");
        
        // Path operations
        System.out.println("Filename: " + path1.getFileName());
        System.out.println("Parent: " + path1.getParent());
        System.out.println("Root: " + path1.getRoot());
        System.out.println("Is absolute: " + path1.isAbsolute());
        
        // Resolve path
        Path base = Paths.get("folder");
        Path relative = Paths.get("sub/file.txt");
        Path full = base.resolve(relative);
        System.out.println("Resolved: " + full);  // folder/sub/file.txt
        
        // Normalize path
        Path messy = Paths.get("folder/../sub/./file.txt");
        System.out.println("Normalized: " + messy.normalize());
    }
}
```

### Directory Walking with NIO

```java
public class DirectoryWalker {
    public static void main(String[] args) throws IOException {
        Path startDir = Paths.get("./");
        
        // Walk through directory tree
        Files.walk(startDir)
            .filter(Files::isRegularFile)
            .forEach(System.out::println);
        
        // With depth limit
        Files.walk(startDir, 2)
            .forEach(System.out::println);
        
        // Find files matching pattern
        Files.find(startDir, Integer.MAX_VALUE,
            (path, attr) -> path.toString().endsWith(".java"))
            .forEach(System.out::println);
        
        // Stream directory contents
        try (DirectoryStream<Path> stream = 
                Files.newDirectoryStream(startDir, "*.txt")) {
            for (Path entry : stream) {
                System.out.println(entry);
            }
        }
    }
}
```

### File Visitor (Advanced)

```java
public class FileVisitorExample {
    public static void main(String[] args) throws IOException {
        Path startDir = Paths.get("./");
        
        Files.walkFileTree(startDir, new SimpleFileVisitor<Path>() {
            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) {
                System.out.println("Visiting: " + file);
                return FileVisitResult.CONTINUE;
            }
            
            @Override
            public FileVisitResult preVisitDirectory(Path dir, BasicFileAttributes attrs) {
                System.out.println("Entering: " + dir);
                return FileVisitResult.CONTINUE;
            }
            
            @Override
            public FileVisitResult visitFileFailed(Path file, IOException exc) {
                System.err.println("Error: " + exc);
                return FileVisitResult.CONTINUE;
            }
        });
    }
}
```

---

## 9. Serialization

### What is Serialization?

**Serialization** = Converting objects to byte streams (for saving/transmission)
**Deserialization** = Converting byte streams back to objects

### Visual: Serialization Process

```
┌─────────────────────┐     ┌─────────────────────┐
│   Object in Memory  │     │   Byte Stream       │
│                     │     │                     │
│  ┌─────────────┐   │     │  ┌─────────────┐   │
│  │   Person    │   │───▶│  │   Bytes     │   │
│  │ name="John" │   │     │  │   ...       │   │
│  │ age=30     │   │     │  └─────────────┘   │
│  └─────────────┘   │     │                     │
└─────────────────────┘     └─────────────────────┘
     Serialization               File/Network
```

### Basic Serialization

```java
import java.io.*;

// Class must implement Serializable
class Person implements Serializable {
    private static final long serialVersionUID = 1L;
    
    private String name;
    private int age;
    private transient String password;  // Won't be serialized
    
    public Person(String name, int age, String password) {
        this.name = name;
        this.age = age;
        this.password = password;
    }
    
    @Override
    public String toString() {
        return "Person{name='" + name + "', age=" + age + 
               ", password='" + password + "'}";
    }
}

public class SerializationExample {
    public static void main(String[] args) {
        Person person = new Person("John", 30, "secret123");
        
        // Serialize
        try (ObjectOutputStream oos = new ObjectOutputStream(
                new FileOutputStream("person.ser"))) {
            oos.writeObject(person);
            System.out.println("Object serialized!");
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Deserialize
        try (ObjectInputStream ois = new ObjectInputStream(
                new FileInputStream("person.ser"))) {
            Person deserialized = (Person) ois.readObject();
            System.out.println("Deserialized: " + deserialized);
            // Password will be null (transient)
        } catch (IOException | ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
}
```

### Serialization with Collections

```java
public class CollectionSerialization {
    public static void main(String[] args) {
        List<Person> people = Arrays.asList(
            new Person("Alice", 25, "pass1"),
            new Person("Bob", 30, "pass2")
        );
        
        // Serialize collection
        try (ObjectOutputStream oos = new ObjectOutputStream(
                new FileOutputStream("people.ser"))) {
            oos.writeObject(people);
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Deserialize collection
        try (ObjectInputStream ois = new ObjectInputStream(
                new FileInputStream("people.ser"))) {
            List<Person> deserialized = (List<Person>) ois.readObject();
            deserialized.forEach(System.out::println);
        } catch (IOException | ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
}
```

### Custom Serialization

```java
class CustomPerson implements Serializable {
    private String name;
    private int age;
    private transient String password;  // Manual handling
    
    // Custom serialization
    private void writeObject(ObjectOutputStream oos) throws IOException {
        oos.defaultWriteObject();  // Write default fields
        oos.writeObject(encrypt(password));  // Custom encryption
    }
    
    // Custom deserialization
    private void readObject(ObjectInputStream ois) 
            throws IOException, ClassNotFoundException {
        ois.defaultReadObject();  // Read default fields
        String encrypted = (String) ois.readObject();
        this.password = decrypt(encrypted);  // Custom decryption
    }
    
    private String encrypt(String s) {
        // Simple encryption (just for demo)
        return new StringBuilder(s).reverse().toString();
    }
    
    private String decrypt(String s) {
        return new StringBuilder(s).reverse().toString();
    }
}
```

---

## 10. Best Practices

### 1. Always Use Try-With-Resources

```java
// ❌ BAD - Resource leak possible
FileReader fr = new FileReader("file.txt");
BufferedReader br = new BufferedReader(fr);
// If exception occurs, resources not closed!

// ✅ GOOD - Auto-closes resources
try (BufferedReader br = new BufferedReader(new FileReader("file.txt"))) {
    // Use br
} catch (IOException e) {
    e.printStackTrace();
}
// br automatically closed!
```

### 2. Buffer Your Streams

```java
// ❌ BAD - Unbuffered
try (FileReader fr = new FileReader("large.txt")) {
    int c;
    while ((c = fr.read()) != -1) {  // Each byte = disk access
        // Process
    }
}

// ✅ GOOD - Buffered
try (BufferedReader br = new BufferedReader(new FileReader("large.txt"))) {
    String line;
    while ((line = br.readLine()) != null) {  // Bulk reading
        // Process
    }
}
```

### 3. Use Appropriate Stream Type

```java
// Text files → Reader/Writer
try (BufferedReader br = new BufferedReader(new FileReader("text.txt"))) {
    String line = br.readLine();
}

// Binary files → InputStream/OutputStream
try (FileInputStream fis = new FileInputStream("image.jpg")) {
    byte[] data = fis.readAllBytes();
}

// Objects → ObjectInputStream/ObjectOutputStream
try (ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream("data.ser"))) {
    oos.writeObject(myObject);
}
```

### 4. Specify Character Encoding

```java
// ❌ BAD - Uses platform default encoding (inconsistent)
try (FileReader fr = new FileReader("file.txt")) {
    // ...
}

// ✅ GOOD - Explicit encoding
try (BufferedReader br = new BufferedReader(
        new InputStreamReader(new FileInputStream("file.txt"), 
        StandardCharsets.UTF_8))) {
    // ...
}
```

### 5. Handle Exceptions Properly

```java
// ❌ BAD - Empty catch
try {
    // I/O code
} catch (IOException e) {
    // Nothing! 😱
}

// ❌ BAD - Print and continue
try {
    // I/O code
} catch (IOException e) {
    e.printStackTrace();  // Don't just print and continue!
}

// ✅ GOOD - Handle appropriately
try {
    // I/O code
} catch (IOException e) {
    logger.error("Failed to process file", e);
    throw new ApplicationException("File processing failed", e);
}
```

### 6. Use Files API (NIO) for Common Operations

```java
// ✅ Simple and clean
try {
    // Read all lines
    List<String> lines = Files.readAllLines(Paths.get("file.txt"));
    
    // Write all lines
    Files.write(Paths.get("output.txt"), lines);
    
    // Copy
    Files.copy(Paths.get("source.txt"), Paths.get("dest.txt"));
    
    // Move/rename
    Files.move(Paths.get("old.txt"), Paths.get("new.txt"));
    
    // Delete
    Files.deleteIfExists(Paths.get("temp.txt"));
} catch (IOException e) {
    e.printStackTrace();
}
```

### 7. Performance Tips

```java
// Use appropriate buffer size
int BUFFER_SIZE = 8192;  // 8KB is a good default

// For large files, process in chunks
try (BufferedInputStream bis = new BufferedInputStream(
        new FileInputStream("large.dat"))) {
    byte[] buffer = new byte[8192];
    int bytesRead;
    while ((bytesRead = bis.read(buffer)) != -1) {
        // Process chunk
    }
}

// Use memory-mapped files for very large files
try (FileChannel channel = FileChannel.open(Paths.get("huge.dat"))) {
    MappedByteBuffer buffer = channel.map(
        FileChannel.MapMode.READ_ONLY, 0, channel.size());
    // Random access to file as if it were in memory
}
```

### 8. Complete Example - Robust File Processing

```java
public class RobustFileProcessor {
    private static final Logger logger = LoggerFactory.getLogger(RobustFileProcessor.class);
    
    public void processFile(String filePath) {
        Path file = Paths.get(filePath);
        
        // Validate file exists
        if (!Files.exists(file)) {
            logger.error("File does not exist: {}", filePath);
            return;
        }
        
        // Validate file is readable
        if (!Files.isReadable(file)) {
            logger.error("File is not readable: {}", filePath);
            return;
        }
        
        try (BufferedReader reader = Files.newBufferedReader(file, StandardCharsets.UTF_8)) {
            String line;
            int lineNumber = 0;
            
            while ((line = reader.readLine()) != null) {
                lineNumber++;
                try {
                    processLine(line);
                } catch (Exception e) {
                    logger.error("Error processing line {}: {}", lineNumber, e.getMessage());
                    // Continue processing other lines
                }
            }
            
            logger.info("Successfully processed {} lines", lineNumber);
            
        } catch (IOException e) {
            logger.error("Error reading file: {}", filePath, e);
            throw new RuntimeException("File processing failed", e);
        }
    }
    
    private void processLine(String line) {
        // Process line logic
    }
}
```

---

## Summary: Java I/O Cheat Sheet

### Choosing the Right Stream

| What you're doing | Use this |
|-------------------|----------|
| Reading text file | `Files.newBufferedReader()` or `BufferedReader + FileReader` |
| Writing text file | `Files.newBufferedWriter()` or `BufferedWriter + FileWriter` |
| Reading binary file | `Files.newInputStream()` or `FileInputStream` |
| Writing binary file | `Files.newOutputStream()` or `FileOutputStream` |
| Reading objects | `ObjectInputStream` |
| Writing objects | `ObjectOutputStream` |
| Reading from memory | `ByteArrayInputStream` or `CharArrayReader` |
| Writing to memory | `ByteArrayOutputStream` or `CharArrayWriter` |

### Common Patterns

```java
// Read text file line by line
try (BufferedReader br = Files.newBufferedReader(Paths.get("file.txt"))) {
    String line;
    while ((line = br.readLine()) != null) {
        // Process line
    }
}

// Write text file
try (BufferedWriter bw = Files.newBufferedWriter(Paths.get("file.txt"))) {
    bw.write("Hello");
    bw.newLine();
    bw.write("World");
}

// Copy file
Files.copy(Paths.get("source.txt"), Paths.get("dest.txt"), 
           StandardCopyOption.REPLACE_EXISTING);

// Read all bytes
byte[] data = Files.readAllBytes(Paths.get("file.dat"));

// Write all bytes
Files.write(Paths.get("output.dat"), data);

// List directory
try (DirectoryStream<Path> stream = Files.newDirectoryStream(Paths.get("."))) {
    stream.forEach(System.out::println);
}
```

### Key Takeaways 🎯

1. **Always close resources** - Use try-with-resources
2. **Buffer streams** for better performance
3. **Specify character encoding** for text files
4. **Use NIO Files API** for simple operations
5. **Handle exceptions** appropriately
6. **Choose the right stream** for your data type
7. **Test with realistic data sizes** for performance

# Can We Completely Depend on NIO and Avoid Others?

**Short answer:** Yes, for most modern applications! But let me explain why, when, and how.

---

## The Evolution of Java I/O

```
Java 1.0 (1996)     Java 1.4 (2002)      Java 7 (2011)      Java 11+ (2018)
     │                    │                   │                   │
     ▼                    ▼                   ▼                   ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  Classic IO │    │   NIO       │    │   NIO.2     │    │  Enhanced   │
│  (Streams)  │───▶│ (Channels,  │───▶│ (Files API, │───▶│  NIO with   │
│  File I/O   │    │  Buffers)   │    │  Paths)     │    │  Java 9+    │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
```

---

## The Truth: NIO Has Replaced Classic IO for Most Use Cases

### What You CAN Do With NIO (and Should)

```java
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.List;

public class PureNIOExample {
    public static void main(String[] args) throws IOException {
        // ✅ Read entire text file
        String content = Files.readString(Paths.get("file.txt"));
        
        // ✅ Write entire text file
        Files.writeString(Paths.get("output.txt"), "Hello World");
        
        // ✅ Read all lines
        List<String> lines = Files.readAllLines(Paths.get("data.txt"));
        
        // ✅ Write lines
        Files.write(Paths.get("output.txt"), lines);
        
        // ✅ Copy files
        Files.copy(Paths.get("source.txt"), Paths.get("dest.txt"));
        
        // ✅ Move/rename
        Files.move(Paths.get("old.txt"), Paths.get("new.txt"));
        
        // ✅ Delete
        Files.deleteIfExists(Paths.get("temp.txt"));
        
        // ✅ Create directories
        Files.createDirectories(Paths.get("a/b/c"));
        
        // ✅ Check file attributes
        boolean exists = Files.exists(Paths.get("file.txt"));
        boolean isDir = Files.isDirectory(Paths.get("folder"));
        long size = Files.size(Paths.get("file.txt"));
        
        // ✅ Get file info
        BasicFileAttributes attrs = Files.readAttributes(
            Paths.get("file.txt"), BasicFileAttributes.class);
        System.out.println("Created: " + attrs.creationTime());
        System.out.println("Modified: " + attrs.lastModifiedTime());
        
        // ✅ Walk directory tree
        Files.walk(Paths.get("."))
            .filter(Files::isRegularFile)
            .forEach(System.out::println);
        
        // ✅ Stream lines from large file (memory efficient)
        try (Stream<String> stream = Files.lines(Paths.get("large.txt"))) {
            stream.filter(line -> line.contains("error"))
                  .forEach(System.out::println);
        }
    }
}
```

---

## Why Choose NIO Over Classic IO?

### 1. **Cleaner, More Intuitive API**

```java
// ❌ Classic IO (verbose)
try (BufferedReader br = new BufferedReader(new FileReader("file.txt"))) {
    String line;
    while ((line = br.readLine()) != null) {
        System.out.println(line);
    }
}

// ✅ NIO (concise)
Files.lines(Paths.get("file.txt")).forEach(System.out::println);
```

### 2. **Better Performance**

```java
// ❌ Classic IO - Disk I/O on every read
try (FileInputStream fis = new FileInputStream("large.dat")) {
    int data;
    while ((data = fis.read()) != -1) {  // System call per byte!
        // Process
    }
}

// ✅ NIO - Memory-mapped files (lightning fast!)
try (FileChannel channel = FileChannel.open(Paths.get("large.dat"))) {
    MappedByteBuffer buffer = channel.map(
        FileChannel.MapMode.READ_ONLY, 0, channel.size());
    // File is now in virtual memory - extremely fast!
}
```

### 3. **Symbolic Links and Advanced File Operations**

```java
// NIO handles symbolic links properly
Path symlink = Paths.get("link_to_file");
Path target = Files.readSymbolicLink(symlink);

// Detect file changes
WatchService watcher = FileSystems.getDefault().newWatchService();
Path dir = Paths.get(".");
dir.register(watcher, 
    StandardWatchEventKinds.ENTRY_CREATE,
    StandardWatchEventKinds.ENTRY_DELETE,
    StandardWatchEventKinds.ENTRY_MODIFY);

// Monitor directory changes
WatchKey key = watcher.take();
for (WatchEvent<?> event : key.pollEvents()) {
    System.out.println("Event: " + event.kind() + 
                       " for " + event.context());
}
```

### 4. **Better Error Messages**

```java
// ❌ Classic IO - Cryptic errors
try {
    new FileReader("nonexistent/file.txt");
} catch (FileNotFoundException e) {
    // Just says file not found, no details
}

// ✅ NIO - Detailed error with path
try {
    Files.readString(Paths.get("nonexistent/file.txt"));
} catch (NoSuchFileException e) {
    System.out.println("File not found: " + e.getFile());
    // Output: File not found: nonexistent/file.txt
}
```

---

## When You Still Need Classic IO

### 1. **Working with Legacy Code or Libraries**

```java
// Many older libraries expect InputStream/OutputStream
public void processInputStream(InputStream is) {
    // Can't change this method signature
}

// Convert NIO to classic IO
Path file = Paths.get("data.dat");
try (InputStream is = Files.newInputStream(file)) {
    processInputStream(is);
}
```

### 2. **Serialization (Object Streams)**

```java
// NIO doesn't have built-in serialization
// Still need ObjectInputStream/ObjectOutputStream

// ❌ Can't do this with NIO
// Files.readObject(path); // Doesn't exist!

// ✅ Still use classic for serialization
try (ObjectInputStream ois = new ObjectInputStream(
        Files.newInputStream(Paths.get("person.ser")))) {
    Person p = (Person) ois.readObject();
}

try (ObjectOutputStream oos = new ObjectOutputStream(
        Files.newOutputStream(Paths.get("person.ser")))) {
    oos.writeObject(new Person("John", 30));
}
```

### 3. **Piped Streams (Inter-Thread Communication)**

```java
// NIO doesn't directly replace piped streams
PipedInputStream pis = new PipedInputStream();
PipedOutputStream pos = new PipedOutputStream(pis);
// Connect threads with pipes

// NIO alternative: Use Channels with pipes
Pipe pipe = Pipe.open();
Pipe.SinkChannel sink = pipe.sink();
Pipe.SourceChannel source = pipe.source();
```

### 4. **Console Input/Output**

```java
// Classic IO for console
try (BufferedReader reader = new BufferedReader(
        new InputStreamReader(System.in))) {
    System.out.print("Enter name: ");
    String name = reader.readLine();
    System.out.println("Hello, " + name);
}

// NIO alternative (Java 9+)
Scanner scanner = new Scanner(System.in);
String name = scanner.nextLine();
```

---

## The Hybrid Approach (Best Practice)

```java
public class ModernIOStrategy {
    
    // Use NIO for MOST file operations
    public void modernFileOps() throws IOException {
        // Reading
        String content = Files.readString(Paths.get("config.json"));
        List<String> lines = Files.readAllLines(Paths.get("data.csv"));
        
        // Writing
        Files.writeString(Paths.get("output.txt"), "New content");
        
        // Walking directories
        Files.walk(Paths.get("src"))
             .filter(p -> p.toString().endsWith(".java"))
             .forEach(System.out::println);
    }
    
    // Use classic IO ONLY when necessary
    public void classicIOForSpecificCases() throws IOException {
        // 1. Serialization
        try (ObjectOutputStream oos = new ObjectOutputStream(
                Files.newOutputStream(Paths.get("data.ser")))) {
            oos.writeObject(myObject);
        }
        
        // 2. Working with legacy APIs
        try (InputStream is = Files.newInputStream(Paths.get("file.dat"))) {
            legacyProcessor.process(is);
        }
        
        // 3. Console input
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(System.in))) {
            String input = reader.readLine();
        }
    }
}
```

---

## Complete Comparison Table

| Feature | Classic IO | NIO | NIO.2 (Files API) |
|---------|------------|-----|-------------------|
| **Introduced** | Java 1.0 | Java 1.4 | Java 7 |
| **Package** | java.io | java.nio | java.nio.file |
| **File I/O** | FileInputStream/FileReader | FileChannel | Files class |
| **Performance** | Moderate | High | High |
| **Memory Mapping** | ❌ | ✅ | ✅ |
| **Symbolic Links** | ❌ | ❌ | ✅ |
| **Directory Watching** | ❌ | ❌ | ✅ |
| **Serialization** | ✅ | ❌ | ❌ |
| **Console I/O** | ✅ | ❌ | ❌ |
| **Pipes** | ✅ | ✅ | ❌ |
| **Error Messages** | Poor | Good | Excellent |
| **API Verbosity** | High | Medium | Low |
| **Learning Curve** | Low | Medium | Low |
| **Recommendation** | Legacy | Specific uses | **PREFERRED** |

---

## Migration Strategy: Classic → NIO

### File Reading Migration

```java
// ❌ OLD (Classic)
try (BufferedReader br = new BufferedReader(new FileReader("file.txt"))) {
    String line;
    while ((line = br.readLine()) != null) {
        System.out.println(line);
    }
}

// ✅ NEW (NIO)
Files.lines(Paths.get("file.txt")).forEach(System.out::println);
```

### File Writing Migration

```java
// ❌ OLD (Classic)
try (BufferedWriter bw = new BufferedWriter(new FileWriter("file.txt"))) {
    bw.write("Hello");
    bw.newLine();
    bw.write("World");
}

// ✅ NEW (NIO)
Files.write(Paths.get("file.txt"), 
            Arrays.asList("Hello", "World"), 
            StandardCharsets.UTF_8);
```

### Copy File Migration

```java
// ❌ OLD (Classic)
try (InputStream is = new FileInputStream("source.txt");
     OutputStream os = new FileOutputStream("dest.txt")) {
    byte[] buffer = new byte[1024];
    int length;
    while ((length = is.read(buffer)) > 0) {
        os.write(buffer, 0, length);
    }
}

// ✅ NEW (NIO)
Files.copy(Paths.get("source.txt"), 
           Paths.get("dest.txt"), 
           StandardCopyOption.REPLACE_EXISTING);
```

### Directory Listing Migration

```java
// ❌ OLD (Classic)
File dir = new File(".");
for (File file : dir.listFiles()) {
    System.out.println(file.getName());
}

// ✅ NEW (NIO)
try (DirectoryStream<Path> stream = 
        Files.newDirectoryStream(Paths.get("."))) {
    stream.forEach(System.out::println);
}
```

---

## Performance Comparison: Real Numbers

```java
public class IOPerformanceTest {
    public static void main(String[] args) throws IOException {
        String testFile = "test.dat";
        int sizeMB = 100;
        
        // Create test file
        byte[] data = new byte[sizeMB * 1024 * 1024];
        Files.write(Paths.get(testFile), data);
        
        // Test 1: Classic IO - FileInputStream
        long start = System.nanoTime();
        try (FileInputStream fis = new FileInputStream(testFile)) {
            byte[] buffer = new byte[8192];
            while (fis.read(buffer) != -1) { }
        }
        long time1 = System.nanoTime() - start;
        
        // Test 2: Classic IO - BufferedInputStream
        start = System.nanoTime();
        try (BufferedInputStream bis = new BufferedInputStream(
                new FileInputStream(testFile))) {
            byte[] buffer = new byte[8192];
            while (bis.read(buffer) != -1) { }
        }
        long time2 = System.nanoTime() - start;
        
        // Test 3: NIO - Files.readAllBytes()
        start = System.nanoTime();
        byte[] allBytes = Files.readAllBytes(Paths.get(testFile));
        long time3 = System.nanoTime() - start;
        
        // Test 4: NIO - FileChannel
        start = System.nanoTime();
        try (FileChannel channel = FileChannel.open(Paths.get(testFile))) {
            ByteBuffer buffer = ByteBuffer.allocate(8192);
            while (channel.read(buffer) != -1) {
                buffer.clear();
            }
        }
        long time4 = System.nanoTime() - start;
        
        // Test 5: NIO - Memory-mapped
        start = System.nanoTime();
        try (FileChannel channel = FileChannel.open(Paths.get(testFile))) {
            MappedByteBuffer buffer = channel.map(
                FileChannel.MapMode.READ_ONLY, 0, channel.size());
            while (buffer.hasRemaining()) {
                buffer.get();
            }
        }
        long time5 = System.nanoTime() - start;
        
        System.out.printf("File size: %d MB\n", sizeMB);
        System.out.printf("FileInputStream: %d ms\n", time1 / 1_000_000);
        System.out.printf("BufferedInputStream: %d ms\n", time2 / 1_000_000);
        System.out.printf("Files.readAllBytes: %d ms\n", time3 / 1_000_000);
        System.out.printf("FileChannel: %d ms\n", time4 / 1_000_000);
        System.out.printf("Memory-mapped: %d ms\n", time5 / 1_000_000);
        
        // Typical output:
        // File size: 100 MB
        // FileInputStream: 8500 ms
        // BufferedInputStream: 350 ms
        // Files.readAllBytes: 280 ms
        // FileChannel: 320 ms
        // Memory-mapped: 50 ms  ⚡ FASTEST!
    }
}
```

---

## When to Use Each Approach

### ✅ Use NIO (Files API) for:

```java
// 1. All file operations (read, write, copy, move, delete)
Files.readString(path);
Files.writeString(path, content);
Files.copy(source, dest);
Files.move(old, new);
Files.deleteIfExists(path);

// 2. Directory operations
Files.createDirectories(path);
Files.walk(path);
Files.list(path);

// 3. File attributes
Files.getLastModifiedTime(path);
Files.size(path);
Files.isDirectory(path);

// 4. Stream processing
Files.lines(path).filter(...).collect(...);

// 5. Symbolic links
Files.createSymbolicLink(target, link);
Files.readSymbolicLink(link);

// 6. Directory watching
WatchService watcher = FileSystems.getDefault().newWatchService();
```

### ✅ Use Classic IO for:

```java
// 1. Serialization (ObjectInputStream/ObjectOutputStream)
new ObjectOutputStream(Files.newOutputStream(path));

// 2. Console input (System.in)
new BufferedReader(new InputStreamReader(System.in));

// 3. Legacy APIs that expect InputStream/OutputStream
void legacyProcess(InputStream is) { ... }
legacyProcess(Files.newInputStream(path));

// 4. Piped streams (inter-thread communication)
PipedInputStream pis = new PipedInputStream();

// 5. PrintStream/PrintWriter for formatted output
PrintWriter pw = new PrintWriter(Files.newBufferedWriter(path));
pw.printf("Hello %s!", name);
```

---

## The Verdict: Yes, But...

### Can you completely depend on NIO?

**YES**, for 95% of modern Java applications:

```java
// This is all you need for most file operations
import java.nio.file.*;

public class ModernApp {
    public static void main(String[] args) throws IOException {
        // Read
        String content = Files.readString(Paths.get("config.json"));
        
        // Write
        Files.writeString(Paths.get("output.txt"), content);
        
        // Process
        Files.lines(Paths.get("data.csv"))
             .skip(1)  // Skip header
             .map(line -> line.split(","))
             .forEach(parts -> System.out.println(parts[0]));
        
        // Navigate
        Files.walk(Paths.get("src"))
             .filter(p -> p.toString().endsWith(".java"))
             .forEach(System.out::println);
    }
}
```

### But keep classic IO for:

1. **Serialization** - Object streams
2. **Console I/O** - System.in/out
3. **Pipes** - Inter-thread communication
4. **Legacy code** - APIs expecting InputStream/OutputStream

---

## Pro Tips for NIO

### 1. Use Paths.get() for creating paths

```java
// Platform independent
Path p1 = Paths.get("folder", "subfolder", "file.txt");
Path p2 = Paths.get("/absolute/path/file.txt");
```

### 2. Use StandardCopyOption for copy/move

```java
Files.copy(source, dest, StandardCopyOption.REPLACE_EXISTING);
Files.move(source, dest, StandardCopyOption.ATOMIC_MOVE);
```

### 3. Use try-with-resources for streams

```java
try (Stream<String> lines = Files.lines(Paths.get("large.txt"))) {
    lines.limit(100).forEach(System.out::println);
}
```

### 4. Handle checked exceptions properly

```java
try {
    Files.readString(Paths.get("file.txt"));
} catch (NoSuchFileException e) {
    System.err.println("File not found: " + e.getFile());
} catch (IOException e) {
    System.err.println("IO error: " + e.getMessage());
}
```

---

## Summary

| Aspect | NIO | Classic IO |
|--------|-----|------------|
| **Modern API** | ✅ Yes | ❌ No |
| **Performance** | ⚡ Fast | 🐢 Slow (unbuffered) |
| **File Operations** | ✅ All | ⚠️ Basic only |
| **Error Handling** | ✅ Excellent | ⚠️ Poor |
| **Directory Walking** | ✅ Yes | ❌ No |
| **Symbolic Links** | ✅ Yes | ❌ No |
| **File Watching** | ✅ Yes | ❌ No |
| **Memory Mapping** | ✅ Yes | ❌ No |
| **Serialization** | ❌ No | ✅ Yes |
| **Console I/O** | ❌ No | ✅ Yes |

**Final Answer:** Yes, you can depend on NIO for nearly everything. Keep classic IO only for serialization, console input, and legacy code. For new projects, **start with NIO and only fall back to classic IO when necessary.**