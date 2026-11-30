---
notion_page_id: 3f5db6aa-17a8-8142-99a7-daca9dd91202
---

**NoClassDefFoundError and ClassNotFoundException**
both `NoClassDefFoundError` and `ClassNotFoundException` are common Java exceptions related to class loading, but they have distinct differences:

**1. Timing of the error:**

- **ClassNotFoundException:** This exception is thrown at **compile time** if the required class is not found on the classpath during compilation. The Java compiler cannot find the class definition while building the bytecode.
- **NoClassDefFoundError:** This error occurs at **runtime** when the JVM tries to dynamically load a class that is referenced by another class but is not on the classpath at that moment. The class was present during compilation but wasn't available when the program ran.