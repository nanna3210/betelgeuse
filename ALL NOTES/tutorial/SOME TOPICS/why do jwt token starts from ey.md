---
notion_page_id: 3f5db6aa-17a8-813e-a6c8-e48d4fa5d2b4
---
JWTs (JSON Web Tokens) often start with **`ey`** simply because of how **Base64URL encoding** works.

Here’s the breakdown:

- A JWT is made up of three parts:  
    **Header.Payload.Signature**  
    Each part is Base64URL-encoded.
    
- The **header** is usually something like:
    
    ```json
    {
      "alg": "HS256",
      "typ": "JWT"
    }
    ```
    
    When this JSON is Base64URL-encoded, it becomes:  
    `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9`
    
- Notice the first two characters: **`ey`**.  
    That’s just the Base64URL representation of the opening curly brace `{` and the first few characters of the JSON string.
    
- In Base64URL encoding:
    
    - `{` → `ew`
    - `"alg"` → continues as `eyJ...`  
        So most JWT headers begin with `ey` because they all start with `{` followed by `"alg"`.

👉 In short: **JWTs start with `ey` because the header JSON, when Base64URL-encoded, produces a string beginning with those characters.** It’s not a special marker—just a coincidence of encoding the standard header structure.

Would you like me to show you a **step-by-step encoding example** (with the raw JSON → Base64URL → JWT) so you can see exactly how `ey` comes out at the start?