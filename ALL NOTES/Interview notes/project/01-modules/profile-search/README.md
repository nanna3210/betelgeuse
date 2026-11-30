---
notion_page_id: 3f5db6aa-17a8-81d0-9e9b-ff897c13194b
---
# Profile Search

## Goal
Add a browsing experience on top of `user_profile` to let an administrator discover users by name or phone number.

## Endpoint
- `GET /api/v1/users/profiles?firstName=&lastName=&phoneNumber=&page=&size=&sort=`

Query parameters are optional. `Pageable` is injected by Spring, so the controller only needs to translate the three filters into a `UserProfileSearchCriteria`.

## Request/Query Object
`UserProfileSearchRequest` lives in `interfaces.rest.request`. It mirrors the search criteria fields and exposes `toCriteria()` so the controller keeps orchestration logic out of the DTO layer. This keeps validation/formatting focused where it belongs.

## Authorization
Search results include multiple rows, so we require the client to be `ROLE_ADMIN`. Any other user gets `USER_FORBIDDEN`, protecting the privacy of other profiles. The existing `ensureCanAccessUser` method continues to allow self-access for the read/update endpoints.

## Flow
1. Controller receives the query parameters via `@ModelAttribute UserProfileSearchRequest`.  
2. It converts to `UserProfileSearchCriteria`.  
3. `SearchUserProfileUseCase` delegates to `UserProfileRepository.search`, which builds a `Specification` to run the wildcard queries via Spring Data.  
4. Results are mapped to `UserProfileResponse` before being returned as a `Page`.

## Questions to Explore
- Should there be tenant filtering once multi-tenancy arrives?  
- Would exposing this to non-admins with a “self-only” variant make sense later?
