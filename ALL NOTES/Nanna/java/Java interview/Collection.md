---
notion_page_id: 3f5db6aa-17a8-8141-9851-c8ee107ce677
---
![hierarchy-of-collection-framework-in-java.webp](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-hierarchy-of-collection-framework-in-java.webp)
![collection-cs1.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-collection-cs1.png)
![choosing.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-choosing.png)
## Methods of Collection

The `Collection` interface includes various methods that can be used to perform different operations on objects. These methods are available in all its subinterfaces.

![java-collection-interface.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-java-Collection-interface.png)

### Collections class
The Java Collections Framework has a member called collections class. The collection class is contained in a package called java.util package. Mainly, the collection class is used along with the static methods which operate on return the collections or on the collections. Each and every method of this class throws the null pointer exception whenever the object or collection passed to any of the methods is null.


### 1. List Interface

The `List` interface is an ordered collection that allows us to add and remove elements like an array. To learn more, visit:
![java-list-interface.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-java-List-interface.png)
### 2. Set Interface

The `Set` interface allows us to store elements in different sets similar to the set in mathematics. It cannot have duplicate elements. To learn more, visit:

### 3. Queue Interface

The `Queue` interface is used when we want to store and access elements in **First In, First Out(FIFO)** manner. To learn more, visit:


## Classes that Implement List

Since `List` is an interface, we cannot create objects from it.

In order to use functionalities of the `List` interface, we can use these classes:

- ArrayList
- LinkedList
- Vector
- Stack!
[[Java-list-interface.webp]]
## Java List vs. Set

Both the `List` interface and the `Set` interface inherits the `Collection` interface. However, there exists some difference between them.

- Lists can include duplicate elements. However, sets cannot have duplicate elements.
- Elements in lists are stored in some order. However, elements in sets are stored in groups like sets in mathematics.
### ArrayList 
In Java, we use the `ArrayList` class to implement the functionality of **resizable-arrays**.

### Java Vector vs. ArrayList

In Java, both `ArrayList` and `Vector` implements the `List` interface and provides the same functionalities. However, there exist some differences between them.

The `Vector` class synchronizes each individual operation. This means whenever we want to perform some operation on vectors, the `Vector` class automatically applies a lock to that operation.
It is because when one thread is accessing a vector, and at the same time another thread tries to access it, an exception called `ConcurrentModificationException` is generated. Hence, this continuous use of lock for each operation makes vectors less efficient.

However, in array lists, methods are not synchronized. Instead, it uses the `Collections.synchronizedList()` method that synchronizes the list as a whole.
### Java Stack Class

The Java collections framework has a class named `Stack` that provides the functionality of the stack data structure.

The `Stack` class extends the `Vector` class.

### QUEUE
innternal ds : FIFO (stack is  LIFO)
Ordered list of object 
new object will be added in the end 
insertion ---> end of the collection 
removal  ----> beginning of the collection 
#### PriorityQueue
#### ArrayDeque 
can insert in both sides --> pollFirst(), pollLast() 
can remove at both sides 







## MAP 

### Hashtable --
capacity- 11
loadfactor - 0.75

<mark style="background: #1EAC29E0;">if thread safety is not  required go for HashMap instead of Hashtable
if thread safety is required then go for  ConcurrentHashmap instead of Hashtable 
</mark>

### hashMap 
capacity 16, load factor 0.75
	underlying data structure hashtable 
**how HASHMAP works internally ???? **


### linkedHashmap --> insertionOrder
hashtable +doubly linked list 
### treemap 
sorted order natural sorting order of the keys :
internal D.S binary Tree 

### Properties class in java 
used to avoid hardcoding 
FileinputStream fis = new FileinputStream(db.properties); 
Properties p = new Properties(); 
p.load(fis); 
String uname = p.getProperty("username"); 
sout(uname); 

### Collections sorting 
Collections.sort(); -->
when you use user defined object  then the class must implement comparable interface in the case of Integer it is already implements comparable interface 
whenever implements Comaparable interface you have to override comareTo()
```java
@Override
public int compareTo(Student s){
	return thid.id - s.id; 
}
// sorting by name 
@Override
public int compareTo(Student s){
	return thid.name.comapareTo(s.name); 
}

```
comparable interface will sort the data based on one value if we want to change the sorting technique we have to manipulate the class which is implementing comparable interface    
to overcome we have compartor interface which has compareTo method which take two arguement 
```java
public class studentComparator implements Comparator{
	public int compareTo(Student s1, Student s2){
		retturn s1.id -s2.id
	}
}

```


Collections.reverse(); 
#### collection collections and Collections framework



### failfast  and failsafe collections
#### faifast collection 
will throw error when we modify the the data while traversing 
ex : arrayList linkedlist  vector  hashSet

 ConcurrentModificationException 
#### failsafe  collection 
will not throw error when we modify the the data while traversing 
ex : ConcurrentHashMap, CopyOnwriteArrayList

#### identityhashMap
allow duplicate key 
### weakhashmap









