---
notion_page_id: 3f5db6aa-17a8-81c0-ac1a-f29e01567920
---
### Identify the output of the below java program and Justify your answer.
```java
class Main { 
	public static void main(String args[]) {
	 Scaler s = new Scaler(5);
	  } 
	}
class InterviewBit{
	InterviewBit(){
	 System.out.println(" Welcome to InterviewBit "); 
	 }
	}
class Scaler extends InterviewBit{
	Scaler(){ 
		System.out.println(" Welcome to Scaler Academy "); 
		} 
	Scaler(int x){
	 this(); 
	 super(); 
	 System.out.println(" Welcome to Scaler Academy 2");
	}
 }
```
The above code will throw the compilation error. It is because the **super()** is used to call the parent class constructor. But there is the condition that super() must be the first statement in the block. Now in this case, if we replace **this()** with **super()** then also it will throw the compilation error. Because this() also has to be the first statement in the block. So in conclusion, we can say that we cannot use **this()** and **super()** keywords in the same block.

### JAVA Interface Evolution   
![interfaceevolution-crop.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-InterfaceEvolution-crop.png)
**Interface In Java 7 And Earlier Versions**  

In Java 7 and earlier versions, following two types of members are allowed in interface.

- Constant variables 
- Abstract methods
```java
public interface CodePumpkinDemo

{

    String CONSTANT_NAME ="pumpkin";

    void abstractMethodOne();

    void abstractMethodTwo();

}
```
Assume that some other classes have also implementated the same interface. After some years, you get a requirement to add another 2 instance methods. How you will do it? 

Modifying this interface will break all classes that extends the interface which means that adding any new method could break millions of lines of code.

Therefore, default methods have introduced as a mechanism to extending interfaces in a backward compatible way. We can add default method to an interface as shown in below code snippet.
```java
interface iCodePumpkin 
{
    String CONSTANT_NAME = "pumpkin";
    void abstractMethodOne();
    void abstractMethodTwo();
     
    default void defaultMethodOne()
    {
        //common code
        System.out.println("First Default Method");
    }
    default void defaultMethodTwo()
    {
        //common code
        System.out.println("Second Default Method");
    }
     
}
```
**Why static Method?**

Java interface static method is similar to default method except that we can’t override them in the implementation classes. This feature helps us in avoiding undesired results incase of poor implementation in implementation classes. 

We can add static methods in our interface _**iCodePumpkin**_ as shown in below code:
```java
interface iCodePumpkin 
{
    static void staticMethodOne()
    {
        
        System.out.println("First Static Method");
    }
    static void staticMethodTwo()
    {
        
        System.out.println("Second Static Method");
    }
}
```

Sometimes, when we want to introduce several default and static methods, they may share some common code base and then it would be nice if we could use private methods in the interface.

This way, we can reuse our code and also prevent it from being exposed to classes that are using or are implementing the interface.

In Java 8, we can not write private methods in interface. But we can achieve this by implementating inner class in interface as shown in below code snippet.
```java
interface iCodePumpkin 
{
    String CONSTANT_NAME = "pumpkin";
    void abstractMethodOne();
    void abstractMethodTwo();
     
    default void defaultMethodOne()
    {
        Hidden.commonCode();
        System.out.println("First Default Method");
    }
    default void defaultMethodTwo()
    {
        Hidden.commonCode();
        System.out.println("Second Default Method");
    }
     
    class Hidden {
        private static void commonCode() {
            // Common Code
        }
    }
}

```

#### **Interface In Java 9**   

To provide a resolution to all such headache, Oracle Corporation is going to introduce one new feature to Interfaces as part of Java SE 9 Release: **Private methods in Interfaces**.

In java 9, additional two members can be included in interface:

- Constant variables
- Abstract methods
- Default methods
- Static methods
- Private methods
- Private Static methods
```java
interface iCodePumpkin 
{
    String CONSTANT_NAME = "pumpkin";
    void abstractMethodOne();
    void abstractMethodTwo();
     
    default void defaultMethodOne()
    {
        commonCode();
        System.out.println("First Default Method");
    }
    default void defaultMethodTwo()
    {
        commonCode();
        System.out.println("Second Default Method");
    }
    static void staticMethodOne()
    {
        commonStaticCode();
        System.out.println("First Static Method");
    }
    static void staticMethodTwo()
    {
        commonStaticCode();
        System.out.println("Second Static Method");
    }
 
    private void commonCode()
    {
        // Common Code
    }
 
    private static void commonStaticCode()
    {
        // Common static method Code
    }
}

```
#### **Important Points About** **Private Methods In Interface**  

1. We cannot use the combination of private and abstract modifiers, because both have different meanings.
2. Private methods must contain body.
3. No need to write Duplicate Code i.e. It increases Code Reusability.
4. We can expose only our intended methods to clients.