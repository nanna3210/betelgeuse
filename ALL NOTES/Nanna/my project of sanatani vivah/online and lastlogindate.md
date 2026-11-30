---
notion_page_id: 3f5db6aa-17a8-81da-9e76-cac0168ddd63
---
Great idea, Nanna! Tracking **last login date** and **online status** is essential for a matrimony app — users want to know if someone is active or available.

Let’s go step-by-step and design this properly.

---

## ✅ 1. Add Fields to the `User` Entity

### Update `User.java`:

```java
@Column(name = "last_login")
private LocalDateTime lastLogin;

@Column(name = "is_online")
private boolean isOnline;
```

You might want to default `isOnline = false` and only update it on login/logout.

---

## ✅ 2. Update on Successful Login

Assuming you have a custom authentication logic (e.g. using Spring Security + JWT), update the fields:

### In your Auth Service:

```java
public void updateLoginStatus(String email) {
    User user = userRepository.findByEmail(email)
        .orElseThrow(() -> new UsernameNotFoundException("User not found"));

    user.setLastLogin(LocalDateTime.now());
    user.setOnline(true);
    userRepository.save(user);
}
```

### On logout:

```java
public void markUserOffline(String email) {
    User user = userRepository.findByEmail(email)
        .orElseThrow(() -> new UsernameNotFoundException("User not found"));

    user.setOnline(false);
    userRepository.save(user);
}
```

---

## ✅ 3. Schedule Cleanup for Online Status (Optional)

You can mark users offline after inactivity using a **scheduler** (e.g., every 10 minutes check and mark inactive users as offline if needed).

### Sample scheduler (optional):

```java
@Scheduled(fixedRate = 600000) // 10 minutes
public void markInactiveUsersOffline() {
    List<User> onlineUsers = userRepository.findByIsOnlineTrue();

    for (User user : onlineUsers) {
        if (user.getLastLogin().isBefore(LocalDateTime.now().minusMinutes(15))) {
            user.setOnline(false);
            userRepository.save(user);
        }
    }
}
```

---

## ✅ 4. Expose in API

### Update User DTO:

```java
private LocalDateTime lastLogin;
private boolean online;
```

So the Angular frontend can show:

- ✅ "Online now"
    
- ⏱ "Last seen: 2 hours ago"
    

---

## ✅ 5. Frontend (Angular) Display

```html
<span *ngIf="user.online" class="text-green-600 font-semibold">🟢 Online</span>
<span *ngIf="!user.online" class="text-gray-500">Last seen: {{ user.lastLogin | date:'short' }}</span>
```

---

## ✅ Summary

|Feature|Implementation|
|---|---|
|Last login|`LocalDateTime lastLogin`|
|Online status|`boolean isOnline`|
|Set on login|Update on successful authentication|
|Set on logout|Update manually or on token expiration|
|Frontend view|Show live status & last seen timestamp|

---

Let me know if you want me to:

- Generate the **updated User class**
    
- Add login API hooks
    
- Show how to track this in JWT-based Spring Security setup
    

We’re almost ready for a working backend! Want to wire it together next?