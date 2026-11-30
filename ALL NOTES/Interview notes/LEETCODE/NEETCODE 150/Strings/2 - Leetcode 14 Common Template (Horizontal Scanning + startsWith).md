---
notion_page_id: 3f5db6aa-17a8-81e2-9fcb-eb04b7aa1080
---
Got it — we’ll **lock in one consistent template**: the **horizontal scanning with `startsWith` approach**. That way you don’t have to juggle multiple versions. Instead, you’ll reuse this template across different variations of problems.

---

## 🔑 Common Template (Horizontal Scanning + startsWith)

```java
public String longestCommonPrefix(String[] strs) {
    if (strs == null || strs.length == 0) return "";
    String prefix = strs[0]; // start with first string
    for (int i = 1; i < strs.length; i++) {
        while (!strs[i].startsWith(prefix)) {
            prefix = prefix.substring(0, prefix.length() - 1);
            if (prefix.isEmpty()) return "";
        }
    }
    return prefix;
}
```

**Core idea:**

- Take the first string as the initial prefix.
- Shrink it until all other strings start with it.
- Return the final prefix.

This is your **reusable skeleton**.

---

## 🎯 Variations of Questions Using Same Template

- **Longest Common Prefix of Strings**  
    Input: `["flower","flow","flight"]` → Output: `"fl"`
    
- **Longest Common Suffix**  
    Trick: Reverse all strings first, apply the same template, then reverse the result.
    
- **Longest Common Prefix in File Paths**  
    Input: `["/usr/local/bin","/usr/local/share","/usr/local/lib"]` → Output: `"/usr/local"`
    
- **Longest Common Prefix in URLs**  
    Input: `["https://example.com/home","https://example.com/help","https://example.com/host"]` → Output: `"https://example.com/h"`
    
- **Longest Common Prefix in DNA Sequences**  
    Input: `["ATCGT","ATCGA","ATCGC"]` → Output: `"ATCG"`
    
- **Longest Common Prefix in Programming Identifiers**  
    Input: `["computeSum","computeAverage","computeMax"]` → Output: `"compute"`
    

---

## ⚡ How to Generalize

- **Prefix → Suffix:** Reverse strings before/after.
- **Strings → Paths/URLs:** Treat them as normal strings.
- **Special domains (DNA, identifiers):** Same template, just different input sets.

---
Excellent choice, Nav — let’s adapt our **horizontal scanning + startsWith template** to solve the **Longest Common Suffix**.

The trick is simple:  
👉 Reverse all strings → apply the same prefix template → reverse the result back.

---

## 🔑 Template for Longest Common Suffix

```java
public String longestCommonSuffix(String[] strs) {
    if (strs == null || strs.length == 0) return "";
    
    // Step 1: Reverse all strings
    for (int i = 0; i < strs.length; i++) {
        strs[i] = new StringBuilder(strs[i]).reverse().toString();
    }
    
    // Step 2: Apply longest common prefix logic
    String prefix = strs[0];
    for (int i = 1; i < strs.length; i++) {
        while (!strs[i].startsWith(prefix)) {
            prefix = prefix.substring(0, prefix.length() - 1);
            if (prefix.isEmpty()) return "";
        }
    }
    
    // Step 3: Reverse the result back
    return new StringBuilder(prefix).reverse().toString();
}
```

---

## 🎯 Example Dry Run

Input: `["running", "jogging", "walking"]`

- Reverse → `["gninnur","gniggoj","gniklaw"]`
- Common prefix → `"gni"`
- Reverse result → `"ing"`

Output: `"ing"`

---

## ⚡ Variations Using Same Template

- **Longest Common Suffix of Words**  
    `"testing", "nesting", "resting"` → `"sting"`
    
- **Longest Common Suffix in File Extensions**  
    `"report.pdf", "summary.pdf", "notes.pdf"` → `".pdf"`
    
- **Longest Common Suffix in Domain Names**  
    `"example.com", "test.com", "demo.com"` → `".com"`
    
- **Longest Common Suffix in DNA Sequences**  
    `"ATCGT", "GCGT", "TCGT"` → `"CGT"`
    

---

So now you don’t need to memorize multiple versions — just one **horizontal scanning template**.

- For **prefix problems** → use directly.
- For **suffix problems** → reverse strings, apply template, reverse result.

Would you like me to also show a **Mermaid diagram dry run** of how the suffix shrinks step‑by‑step (like we did for prefix), so you can visualize the reversal trick in action?