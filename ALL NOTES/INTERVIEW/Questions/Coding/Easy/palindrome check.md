---
notion_page_id: 3f5db6aa-17a8-8157-b991-e8aa2c032b09
---

Great! Let's tackle the classic **palindrome check** with **three different approaches**:

> ✅ **Goal**: Given a string, determine if it reads the same forward and backward, **ignoring case and non-alphanumeric characters**.

---

## ✅ 1. Two-Pointer Approach (Recommended)

### 💡 Idea:

- Use two pointers: one from the start, one from the end.
    
- Skip non-alphanumeric characters.
    
- Compare characters ignoring case.
    

### 🔧 Code (Java):

```java
public class PalindromeTwoPointer {

    public static boolean isPalindrome(String s) {
        int left = 0, right = s.length() - 1;

        while (left < right) {
            while (left < right && !Character.isLetterOrDigit(s.charAt(left))) left++;
            while (left < right && !Character.isLetterOrDigit(s.charAt(right))) right--;

            if (Character.toLowerCase(s.charAt(left)) != Character.toLowerCase(s.charAt(right))) {
                return false;
            }

            left++;
            right--;
        }

        return true;
    }

    public static void main(String[] args) {
        String input = "A man, a plan, a canal: Panama";
        System.out.println(isPalindrome(input));  // true
    }
}
```

---

## ✅ 2. HashMap-Based Frequency Check (⚠️ Not Suitable for Palindromes)

### ❌ Note:

HashMap is **not ideal** for checking palindromes — it's used to check **anagram potential** or **character symmetry**, but can't verify character _positions_. So this approach can't _directly_ determine if a string is a palindrome.

If you **really want to try**, you could:

- Count frequencies.
    
- Check if **at most one** character has an odd frequency.
    
- But this only works for **permutation of a palindrome**, **not actual** palindromes.
    

> ✅ Conclusion: **HashMap is not suitable** for this problem **if position matters**, which it does in palindrome checking.

---

## ✅ 3. Brute-Force Approach

### 💡 Idea:

- Clean the string (remove non-alphanumerics, convert to lowercase).
    
- Reverse the string and compare it to the cleaned string.
    

### 🔧 Code (Java):

```java
public class PalindromeBruteForce {

    public static boolean isPalindrome(String s) {
        StringBuilder clean = new StringBuilder();

        for (char c : s.toCharArray()) {
            if (Character.isLetterOrDigit(c)) {
                clean.append(Character.toLowerCase(c));
            }
        }

        String cleanedStr = clean.toString();
        String reversedStr = clean.reverse().toString();

        return cleanedStr.equals(reversedStr);
    }

    public static void main(String[] args) {
        String input = "A man, a plan, a canal: Panama";
        System.out.println(isPalindrome(input));  // true
    }
}
```

---

### 🧠 Summary Table

|Approach|Valid for Palindromes?|Time|Space|Notes|
|---|---|---|---|---|
|Two-Pointer|✅ Yes|O(n)|O(1)|Best efficiency, clean solution|
|HashMap|❌ No|—|—|Doesn't preserve order, not applicable|
|Brute-Force|✅ Yes|O(n)|O(n)|Easy, but less efficient (uses reverse)|

---

Let me know if you'd like the code in another language or an explanation of regex-based cleanup!

STREAM 
```java
  
public class NannaPractice {  
          
      
public static void main ( String[] args ) {  
       String input = "A man, a plan, a canal: Panama";  
       System.out.println(isPalindrome(input));  
    }  
    private static boolean isPalindrome ( String input ) {  
       String cleanedString =  
             input.chars ().mapToObj ( x -> ( char ) x ).filter ( x -> Character.isLetterOrDigit ( x ) ).map ( x -> String.valueOf ( Character.toLowerCase ( x ) ) ).collect ( Collectors.joining () );  
       String string = new StringBuilder ( cleanedString ).reverse ().toString ();  
       return string.equals ( cleanedString );  
    }  
    }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

