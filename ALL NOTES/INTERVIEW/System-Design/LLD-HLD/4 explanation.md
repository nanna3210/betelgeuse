Flyweight Design Pattern ek structural design pattern hai jo Gang of Four (GoF) ke book mein introduce hua tha. Yeh pattern memory optimization ke liye use hota hai jab aapke system mein bahut saare similar objects create karne padte hain. Chaliye isko detail mein samjhte hain.

### Flyweight Design Pattern Kab Use Hota Hai?
Flyweight pattern tab use hota hai jab:
- Aapke application mein large number of objects hote hain jo similar hote hain, lekin unme kuch common state (data) hota hai jo repeat hota hai.
- Memory usage high ho rahi ho kyunki har object apna separate data store kar raha hai, jaise RAM kam pad jaaye.
- Objects ko create karne ka cost high hai, aur aap unhe share kar sakte hain bina functionality kharab kiye.
- Real-world scenarios mein, yeh graphics rendering, caching, ya text processing mein common hai, jahaan millions of objects (jaise characters ya shapes) create hone padte hain.

Yeh pattern "lightweight" objects banata hai by sharing common parts, isliye iska naam Flyweight hai (boxing term se inspired, jahaan lightweight boxers efficient hote hain).

### Konsa Problem Solve Karta Hai?
Yeh mainly memory consumption aur performance ke problems solve karta hai:
- **High Memory Usage:** Jab aap bahut saare objects create karte hain jo similar hote hain (jaise ek game mein hazaron trees, sabka shape same lekin position alag), toh har object mein common data (jaise texture ya color) duplicate store hota hai, jo RAM waste karta hai.
- **Scalability Issues:** Large-scale systems mein (jaise word processors ya games), agar har object full data hold kare, toh application slow ho jaati hai ya crash kar sakti hai.
- **Object Creation Overhead:** Bina sharing ke, har baar naya object banana padta hai, jo time aur resources le leta hai.

Flyweight se, common state (intrinsic state) ko share kiya jata hai, aur unique state (extrinsic state) ko externally pass kiya jata hai, jisse memory save hoti hai (kai baar 90% tak reduction).

### Agar Ye Design Pattern Use Na Karein To Kya Code Rehta Hai?
Bina Flyweight ke, aap traditional tarike se objects create karte hain, jahaan har object apna full state store karta hai. Yeh lead karta hai duplication aur high memory use ko.

Example (Java mein, ek simple Tree class ke liye jahaan hazaron trees hain game mein):
```java
public class Tree {
    private String type; // Common, jaise "Oak"
    private String color; // Common, jaise "Green"
    private String texture; // Common, jaise image path
    private int x; // Unique position
    private int y; // Unique position

    public Tree(String type, String color, String texture, int x, int y) {
        this.type = type;
        this.color = color;
        this.texture = texture;
        this.x = x;
        this.y = y;
    }

    public void draw() {
        System.out.println("Drawing tree at (" + x + ", " + y + ") with type: " + type + ", color: " + color);
    }
}

// Client code
public class Forest {
    private List<Tree> trees = new ArrayList<>();

    public void plantTree(String type, String color, String texture, int x, int y) {
        Tree tree = new Tree(type, color, texture, x, y); // Har baar full naya object
        trees.add(tree);
    }

    public void drawAll() {
        for (Tree tree : trees) {
            tree.draw();
        }
    }
}
```
- **Problems:** Agar 1,000,000 trees hain aur sab "Oak" type ke, toh type, color, texture har object mein duplicate store honge, jo megabytes RAM waste karega. Har object ka size bada hoga.

### After Using Flyweight, Kya Code Rehta Hai?
Flyweight use karne ke baad, common state (intrinsic: type, color, texture) ko share kiya jata hai ek shared object mein, aur unique state (extrinsic: x, y) ko externally pass kiya jata hai. Factory use karke objects share kiye jaate hain.

Modified Code:
```java
// Flyweight Interface
public interface TreeFlyweight {
    void draw(int x, int y); // Extrinsic state pass kiya jata hai
}

// Concrete Flyweight
public class TreeType implements TreeFlyweight {
    private String type; // Intrinsic
    private String color; // Intrinsic
    private String texture; // Intrinsic

    public TreeType(String type, String color, String texture) {
        this.type = type;
        this.color = color;
        this.texture = texture;
    }

    @Override
    public void draw(int x, int y) {
        System.out.println("Drawing tree at (" + x + ", " + y + ") with type: " + type + ", color: " + color);
    }
}

// Flyweight Factory
public class TreeFactory {
    private static Map<String, TreeFlyweight> flyweights = new HashMap<>();

    public static TreeFlyweight getTreeType(String type, String color, String texture) {
        String key = type + "-" + color + "-" + texture; // Unique key for sharing
        TreeFlyweight flyweight = flyweights.get(key);
        if (flyweight == null) {
            flyweight = new TreeType(type, color, texture);
            flyweights.put(key, flyweight);
        }
        return flyweight; // Share existing if possible
    }
}

// Client code
public class Forest {
    private List<TreeModel> trees = new ArrayList<>();

    private static class TreeModel {
        TreeFlyweight flyweight;
        int x, y;

        TreeModel(TreeFlyweight flyweight, int x, int y) {
            this.flyweight = flyweight;
            this.x = x;
            this.y = y;
        }

        void draw() {
            flyweight.draw(x, y);
        }
    }

    public void plantTree(String type, String color, String texture, int x, int y) {
        TreeFlyweight flyweight = TreeFactory.getTreeType(type, color, texture);
        TreeModel tree = new TreeModel(flyweight, x, y);
        trees.add(tree);
    }

    public void drawAll() {
        for (TreeModel tree : trees) {
            tree.draw();
        }
    }
}
```
- **Fayde:** Ab sirf unique flyweights create honge (jaise ek "Oak-Green" flyweight sab trees share karenge), memory save hogi. 1,000,000 trees ke liye bhi sirf kuch flyweights honge.

### Step by Step Kaise Implement Karein? Kya Rule Hai?
Implement karne ke liye ye steps follow karein:

1. **Identify States:** Object ke state ko divide karein:
   - Intrinsic State: Shared aur immutable (jaise type, color).
   - Extrinsic State: Unique aur external (jaise position, context).

2. **Create Flyweight Interface:** Ek interface ya abstract class banayein jo operations define kare, aur extrinsic state ko parameters mein le.

3. **Create Concrete Flyweight Classes:** Interface ko implement karein, intrinsic state store karein, aur operations mein extrinsic use karein. Yeh classes immutable honi chahiye.

4. **Create Flyweight Factory:** Ek factory class banayein jo flyweights manage kare (jaise HashMap mein store). Yeh check karega ki existing flyweight hai ya nahi; agar hai toh share kare, warna naya banaye. Yeh singleton ya static ho sakti hai.

5. **Create Client/Context:** Client flyweight factory se flyweight le, extrinsic state pass kare, aur operations call kare.

**Rules:**
- Flyweights immutable hone chahiye (intrinsic state change na ho).
- Factory use karke hi flyweights create karein taaki sharing ensure ho.
- Extrinsic state ko flyweight mein store na karein; hamesha pass karein.
- Thread-safety consider karein (jaise concurrent map use karein agar multi-threaded).
- Avoid heavy computations in flyweights; yeh lightweight hone chahiye.
- Follow OCP: Naya flyweight add karne se existing code nahi badalta.

### Kya Kya Components Hai?
- **Flyweight Interface/Abstract Class:** Common operations define karta hai.
- **Concrete Flyweight:** Actual shared object, intrinsic state hold karta hai.
- **Flyweight Factory:** Flyweights create aur manage karta hai, sharing ensure karta hai.
- **Client/Context:** Flyweights use karta hai, extrinsic state provide karta hai.
- (Optional) **Unshared Concrete Flyweight:** Agar kuch objects share na karne ho, toh alag class.

### Ek Real World Most Used Example
Ek most used real-world example hai **text editors ya word processors mein character rendering** (jaise Microsoft Word ya Google Docs).

- **Problem:** Ek document mein lakhs characters hote hain (jaise 'a' hazaron baar). Agar har character ek separate object ho, toh har mein font, size, style (bold/italic) store karna padega, jo memory waste karega.
- **Flyweight Use:** Intrinsic state (font, size, style) ko share kiya jata hai. Ek "Arial-12-Bold" flyweight sab 'a' characters share karte hain. Extrinsic state (position in document, color if unique) externally pass kiya jata hai.
- **Code Snippet Idea:** Flyweight: CharFlyweight (font, size store). Factory: CharFactory (shared chars manage). Client: Document class jo positions pass karke render karta hai.
- **Fayde:** Memory efficient, specially large documents ke liye. Java mein String interning (string pool) bhi similar flyweight concept use karta hai.

Yeh pattern games (Unity/ Unreal Engine mein sprites), GUI libraries (jaise Java AWT), ya caching systems mein bahut use hota hai. Agar aapko code run karna ho ya specific language mein example, toh batayein!