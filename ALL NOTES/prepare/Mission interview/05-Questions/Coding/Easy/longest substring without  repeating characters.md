---
notion_page_id: 3f5db6aa-17a8-819c-8b4a-f9963c0b91f3
---

```java

import java.util.HashMap;
import java.util.Map;

public class LongestSubstring {
    public static void main(String[] args) {
        String s = "abcabcbbdefghi";

        Map<Character, Integer> stringMap = new HashMap<>();
        int start = 0;
        int maxLength = 0;

        for (int end = 0; end < s.length(); end++) {
            char currentChar = s.charAt(end);

            // If character is repeated inside the current window
            if (stringMap.containsKey(currentChar) && stringMap.get(currentChar) >= start) {
                start = stringMap.get(currentChar) + 1;
            }

            // Update the latest index of the current character
            stringMap.put(currentChar, end);

            // Update maxLength
            maxLength = Math.max(maxLength, end - start + 1);
        }

        System.out.println("Length of longest substring without repeating characters: " + maxLength);
    }
}

```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

