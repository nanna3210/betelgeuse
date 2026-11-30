---
notion_page_id: 3f5db6aa-17a8-8143-958b-d17acc350692
---
```java 
int buyDay = 0;
int sellDay = 0;
for (int i = 1; i < arr.length; i++) {
    int profit = arr[i] - minPrice;
    if (profit > maxProfit) {
        maxProfit = profit;
        sellDay = i;
    }
    if (arr[i] < minPrice) {
        minPrice = arr[i];
        buyDay = i;
    }
}
System.out.println("Max Profit: " + maxProfit);
System.out.println("Buy Day: " + buyDay + ", Sell Day: " + sellDay);

```

```java 
  
int arr[] = {7,1,5,3,6,4};  
int minPrice = Integer.MAX_VALUE;  
int maxProfit = Integer.MIN_VALUE;  
for ( int price : arr ) {  
    if(price< minPrice){  
       minPrice = price;  
    }    if(price - minPrice >maxProfit ){  
       maxProfit = price - minPrice;  
    }}  
System.out.println (maxProfit);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

