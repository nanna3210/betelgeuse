---
notion_page_id: 3f5db6aa-17a8-81f0-8b08-ff778c9f8b55
---
# Ultimate Angular Developer Interview Question Bank

> Segregated by experience level (2 Years / 4 Years), plus a Top 40 Most Asked section and an Angular Version History section with version-specific questions.

---

## Table of Contents
1. [Top 40 Most Asked Questions](#top-40-most-asked-questions)
2. [2 Years Experience Questions](#2-years-experience-questions)
3. [4 Years Experience Questions](#4-years-experience-questions)
4. [Angular Version History & Version-Specific Questions](#angular-version-history--version-specific-questions)

---

## Top 40 Most Asked Questions

1. What is Angular and how is it different from AngularJS?
2. What is the difference between Component and Directive?
3. Explain the Angular component lifecycle hooks (ngOnInit, ngOnChanges, ngOnDestroy, etc.) and their order.
4. What is data binding? Explain its types (Interpolation, Property, Event, Two-way).
5. What is the difference between `ngOnInit()` and constructor?
6. What is Dependency Injection (DI) and how does Angular implement it?
7. What are Angular Modules (NgModules) and why are they used?
8. What is the difference between `@Input()` and `@Output()`?
9. Explain Angular's Change Detection mechanism.
10. What is the difference between `Observable` and `Promise`?
11. What is RxJS and why is it used in Angular?
12. Explain common RxJS operators (map, filter, switchMap, mergeMap, concatMap, debounceTime).
13. What is the difference between `switchMap`, `mergeMap`, `concatMap`, and `exhaustMap`?
14. What is a Service in Angular and how is it different from a Component?
15. What is Dependency Injection hierarchy (root, module, component level providers)?
16. What is the purpose of `providedIn: 'root'`?
17. What is Angular Routing? How do you configure routes?
18. What are Route Guards (CanActivate, CanDeactivate, Resolve, CanLoad)?
19. What is Lazy Loading and why is it important?
20. What is the difference between Reactive Forms and Template-driven Forms?
21. How do you implement form validation in Angular?
22. What are Pipes? Difference between Pure and Impure pipes?
23. What is the `async` pipe and how does it help with memory management?
24. What is `ng-template`, `ng-container`, and `ng-content`?
25. What is `*ngIf`, `*ngFor`, and `*ngSwitch`? How do trackBy functions help?
26. What is the difference between `ViewChild` and `ContentChild`?
27. What is `@HostListener` and `@HostBinding`?
28. What is the difference between Subject, BehaviorSubject, ReplaySubject, and AsyncSubject?
29. How do you handle HTTP requests in Angular? Explain `HttpClient`.
30. What are Interceptors and how are they used?
31. What is Angular CLI and what commands do you commonly use?
32. What is AOT (Ahead-of-Time) vs JIT (Just-in-Time) compilation?
33. What is the difference between `Renderer2` and direct DOM manipulation?
34. How do you optimize Angular application performance?
35. What is ViewEncapsulation in Angular?
36. What is the difference between `ElementRef` and `Renderer2`?
37. What is the difference between Module-based architecture and Standalone Components?
38. What is Signals in Angular and why were they introduced?
39. How does Angular handle memory leaks and how do you prevent them (unsubscribe strategies)?
40. What is Server-Side Rendering (SSR) and how does Angular Universal work?

---

## 2 Years Experience Questions

### Core Concepts
1. What is Angular? Explain its architecture (Modules, Components, Templates, Services, Directives).
2. What is a Component? Explain the structure of a `@Component` decorator.
3. What are Directives? Differentiate between Component Directives, Attribute Directives, and Structural Directives.
4. Explain Data Binding and its 4 types with examples.
5. What is Interpolation? How is it different from Property Binding?
6. What is Two-Way Data Binding and how does `[(ngModel)]` work?
7. Explain the Component Lifecycle Hooks. Why is `ngOnInit` preferred over the constructor for initialization logic?
8. What is `@Input()` and `@Output()`? How do you pass data between parent and child components?
9. What is `EventEmitter` and how is it used?
10. What is a Service? How do you create and inject a service?
11. What is Dependency Injection? Explain the role of the Angular Injector.
12. What is `providedIn: 'root'` vs providing a service in a module's `providers` array?
13. What are Pipes? Name some built-in pipes (date, currency, uppercase, lowercase, async).
14. How do you create a Custom Pipe?
15. What is the difference between Pure and Impure Pipes?
16. What are Template-driven forms? How do you implement basic validation?
17. What is `FormsModule` vs `ReactiveFormsModule`?
18. What is Angular Routing? How do you set up basic routes using `RouterModule`?
19. What are Route Parameters and how do you access them using `ActivatedRoute`?
20. What is `routerLink` vs `[routerLink]`?
21. What is `*ngIf`, `*ngFor`, `*ngClass`, and `*ngStyle`? Give examples.
22. What is `ng-content` and how is content projection used?
23. What is the difference between `ViewChild` and `ViewChildren`?
24. What is `HttpClient` and how do you make GET/POST requests?
25. How do you handle errors in HTTP calls using `catchError`?
26. What is an Observable? How is it different from an array?
27. What are common RxJS operators you've used (map, filter, tap)?
28. What is the difference between `subscribe()` and `async` pipe usage in templates?
29. What is Angular CLI? List commonly used commands (`ng new`, `ng generate`, `ng serve`, `ng build`).
30. What is the `app.module.ts` file and what does it contain?
31. What is `index.html` and `main.ts`'s role in bootstrapping an Angular app?
32. What is `environment.ts` used for?
33. How do you style components? Explain ViewEncapsulation (Emulated, None, ShadowDom).
34. What is the difference between `npm install` and `npm ci`?
35. What is `package.json` and `angular.json` used for?
36. How do you debug an Angular application?
37. What is the difference between `let` and template reference variables (`#myRef`)?
38. What is the difference between `null` and `undefined` checks using safe navigation operator (`?.`)?
39. What is TypeScript and why does Angular use it?
40. Explain interfaces vs classes in TypeScript with respect to Angular models.

---

## 4 Years Experience Questions

### Advanced Architecture & Performance
1. Explain Angular's Change Detection strategy in depth. What is `ChangeDetectionStrategy.OnPush` and how does it improve performance?
2. How does Zone.js work with Angular's change detection?
3. What are Signals and how do they reduce reliance on Zone.js?
4. Explain the difference between AOT and JIT compilation, and Ivy renderer's impact on bundle size and performance.
5. How do you implement Lazy Loading with Angular Routing, and what is Preloading Strategy?
6. Explain the difference between `CanActivate`, `CanActivateFn`, `CanDeactivate`, `Resolve`, and `CanMatch` guards.
7. How do you implement Route Resolvers and when would you use them?
8. What is the difference between Module-based architecture and Standalone Components/APIs (introduced in Angular 14+)?
9. How do you architect a large-scale Angular application (feature modules, shared modules, core modules)?
10. Explain Micro-frontend architecture with Angular (Module Federation).

### RxJS & State Management
11. Explain the difference between `Subject`, `BehaviorSubject`, `ReplaySubject`, and `AsyncSubject` with use cases.
12. Differentiate between `switchMap`, `mergeMap`, `concatMap`, and `exhaustMap` with real-world examples.
13. How do you handle race conditions in HTTP calls using RxJS?
14. What is `combineLatest`, `forkJoin`, `zip`, and `withLatestFrom`? When do you use each?
15. How do you prevent memory leaks with Observables? Explain `takeUntil`, `take(1)`, and `async` pipe strategies.
15a. What is `shareReplay` and why is it used for caching HTTP responses?
16. Explain State Management approaches in Angular (NgRx, Akita, Services with BehaviorSubject, Signals-based state).
17. Explain NgRx core concepts: Store, Actions, Reducers, Selectors, Effects.
18. How do Effects handle side effects (e.g., API calls) in NgRx?
19. What is the difference between `@ngrx/component-store` and `@ngrx/store`?

### Forms & Validation
20. How do you build dynamic forms using `FormArray` and `FormBuilder`?
21. How do you implement custom synchronous and asynchronous validators?
22. How do you implement cross-field validation (e.g., password match)?
23. What is `ControlValueAccessor` and how do you create a custom form control?

### Dependency Injection & Advanced DI
24. Explain hierarchical dependency injection and injector tree (Root, Module, Component, Element injectors).
25. What is `InjectionToken` and when would you use it?
26. What is the difference between `useClass`, `useValue`, `useFactory`, and `useExisting` providers?
27. What is `multi: true` in providers and when is it used (e.g., HTTP Interceptors)?
28. Explain the `inject()` function introduced for functional injection.

### Performance Optimization
29. How do you optimize Angular bundle size (tree-shaking, lazy loading, differential loading)?
30. What is `trackBy` in `*ngFor` and how does it improve rendering performance?
31. How do you implement virtual scrolling using Angular CDK?
32. What is `NgZone.runOutsideAngular()` and when would you use it?
33. How do you debounce/throttle user input efficiently (search-as-you-type)?
34. Explain memoization techniques for pipes and computed values.

### Testing
35. How do you write Unit Tests for Components, Services, and Pipes using Jasmine/Karma?
36. How do you mock dependencies using `TestBed` and `spyOn`?
37. What is the difference between Shallow Testing and Deep Testing of components?
38. How do you test asynchronous code (using `fakeAsync`, `tick()`, `waitForAsync`)?
39. How do you write E2E tests (Cypress/Protractor/Playwright) for Angular apps?

### SSR, PWA & Security
40. What is Angular Universal and how does Server-Side Rendering (SSR) work?
41. What is Hydration in Angular SSR (Angular 16+)?
42. How do you implement a Progressive Web App (PWA) using Angular Service Worker?
43. How does Angular prevent XSS attacks (sanitization, `DomSanitizer`)?
44. What is CSRF protection in Angular's `HttpClient`?
45. How do you implement Content Security Policy (CSP) in an Angular app?

### Interceptors & HTTP
46. How do you implement an HTTP Interceptor for adding auth tokens and handling 401 errors globally?
47. How do you chain multiple interceptors and control their order?
48. How do you implement retry logic for failed HTTP requests using RxJS `retry` / `retryWhen`?

### Miscellaneous Advanced
49. What is `Renderer2` and why should it be preferred over direct DOM manipulation?
50. Explain Content Projection with multiple slots using `ng-content` and `select`.
51. What is `ng-template`, `TemplateRef`, and `ViewContainerRef` used for dynamic component creation?
52. How do you create and use Dynamic Components (`ViewContainerRef.createComponent`)?
53. What is the difference between `@ViewChild` static vs dynamic queries?
54. How do you implement internationalization (i18n) in Angular?
55. What are Angular Schematics and how do you create a custom schematic?
56. Explain the role of `zone.js` removal in Angular's roadmap toward Zoneless applications.

---

## Angular Version History & Version-Specific Questions

### AngularJS (1.x) vs Angular (2+)
- **Why it changed:** AngularJS used a JavaScript-based MVC framework with two-way binding via `$scope` and digest cycles, causing performance issues for large apps. Angular (2+) was a complete rewrite in TypeScript with a component-based architecture, better performance, mobile support, and improved tooling.

**Questions:**
1. Why was Angular completely rewritten from AngularJS? What were the major pain points?
2. What is the difference between `$scope` (AngularJS) and Component-based architecture (Angular)?
3. Why does Angular use TypeScript instead of plain JavaScript?

---

### Angular 2 (2016)
- **Why it came up:** First major rewrite — introduced Components, TypeScript, modules, and a new dependency injection system to address performance and scalability issues of AngularJS.

**Questions:**
4. What were the key architectural changes introduced in Angular 2 compared to AngularJS?
5. Why did Angular move from controllers to components?

---

### Angular 4 (2017)
- **Why it came up:** Improved view engine reducing generated code size by ~60%, introduced `*ngIf/else`, and animation package separation.

**Questions:**
6. What improvements did Angular 4 bring to the View Engine and bundle size?
7. What is `*ngIf` and `else` template syntax introduced in Angular 4?
8. Why was the animations package (`@angular/animations`) separated into its own module?

---

### Angular 5 (2017)
- **Why it came up:** Introduced build optimizer, AOT compilation by default, and `HttpClient` to replace the deprecated `Http` module.

**Questions:**
9. Why was `HttpClient` introduced to replace the old `Http` module? What advantages does it provide?
10. What is the Build Optimizer and how does it reduce bundle size?
11. Why did Angular 5 make AOT compilation the default for production builds?

---

### Angular 6 (2018)
- **Why it came up:** Focused on toolchain improvements — Angular Elements, CLI workspaces, `ng update`/`ng add`, and tree-shakable providers (`providedIn`).

**Questions:**
12. What are Angular Elements and what problem do they solve?
13. What is `providedIn: 'root'` and how does it enable tree-shakable services (introduced in Angular 6)?
14. What is the purpose of `ng update` and `ng add` commands?

---

### Angular 7 (2018)
- **Why it came up:** Performance improvements in CLI, introduced virtual scrolling and drag-and-drop via Angular CDK, and improved application performance with bundle budgets.

**Questions:**
15. What is Virtual Scrolling (CDK Virtual Scroll) introduced in Angular 7, and how does it improve performance for large lists?
16. What is Angular CDK and what components does it provide (drag-and-drop, overlay, etc.)?

---

### Angular 8 (2019)
- **Why it came up:** Introduced differential loading (separate bundles for modern vs legacy browsers), dynamic imports for lazy-loaded routes (`loadChildren` syntax change), and a preview of Ivy renderer.

**Questions:**
17. What is Differential Loading and how does it benefit modern browsers?
18. How did the syntax for lazy-loaded routes (`loadChildren`) change in Angular 8?
19. What is the Ivy renderer and why was it introduced (preview in Angular 8, default in Angular 9)?

---

### Angular 9 (2020)
- **Why it came up:** Ivy became the default rendering engine for all apps — smaller bundle sizes, faster compilation, improved debugging, better type checking.

**Questions:**
20. What is Ivy and how does it differ from the previous View Engine?
21. What benefits did Ivy bring in terms of bundle size, build times, and debugging (e.g., improved error messages)?
22. What is the role of `ngcc` (Angular Compatibility Compiler) introduced with Ivy?

---

### Angular 10 (2020)
- **Why it came up:** A minor release focused on quality, stricter type checking, and warnings for CommonJS imports affecting bundle size.

**Questions:**
23. What is the new stricter project setup (strict mode) introduced in Angular 10's CLI, and why is it useful?
24. Why does Angular 10 warn about CommonJS module imports?

---

### Angular 11 (2020)
- **Why it came up:** Improved build performance with faster builds, automatic font inlining, and updated Hot Module Replacement (HMR) support.

**Questions:**
25. What is automatic inline font optimization introduced in Angular 11, and how does it improve performance?
26. What is Hot Module Replacement (HMR) and how does it improve developer experience?

---

### Angular 12 (2021)
- **Why it came up:** Deprecated the old View Engine completely (Ivy-only), introduced Nullish Coalescing support, and inline Sass support, plus a push toward Angular Universal/SSR usability.

**Questions:**
27. Why did Angular 12 fully deprecate the View Engine in favor of Ivy?
28. What is Nullish Coalescing (`??`) and how is it used in Angular templates?
29. What deprecations were introduced regarding `IE11` support starting from Angular 12?

---

### Angular 13 (2021)
- **Why it came up:** Dropped IE11 support entirely, moved to Webpack 5, simplified APIs for dynamic component creation (`ViewContainerRef.createComponent` without `ComponentFactoryResolver`), and improved Angular CLI persistent build cache.

**Questions:**
30. Why did Angular 13 drop support for Internet Explorer 11? What benefits does this bring (e.g., smaller polyfills)?
31. How did dynamic component creation APIs change in Angular 13 (removal of `ComponentFactoryResolver`)?
32. What is Persistent Build Cache in Angular CLI and how does it speed up builds?

---

### Angular 14 (2022)
- **Why it came up:** Introduced Standalone Components, Directives, and Pipes (developer preview) to reduce boilerplate of NgModules; added typed Reactive Forms and `inject()` function support outside constructors.

**Questions:**
33. What are Standalone Components and how do they reduce the need for NgModules?
34. What are Typed Reactive Forms introduced in Angular 14, and why are they important for type safety?
35. What is the `inject()` function and how does it differ from constructor-based DI?
36. What is `CanMatch` guard introduced in Angular 14 and how is it different from `CanLoad`?

---

### Angular 15 (2022)
- **Why it came up:** Standalone APIs became stable, introduced Directive Composition API, Image directive (`NgOptimizedImage`) for performance, and stable standalone bootstrap (`bootstrapApplication`).

**Questions:**
37. What is `NgOptimizedImage` directive and how does it improve performance (lazy loading, preventing layout shift)?
38. What is the Directive Composition API and what problem does it solve?
39. How do you bootstrap a standalone Angular application using `bootstrapApplication()`?

---

### Angular 16 (2023)
- **Why it came up:** Introduced Signals (developer preview) for fine-grained reactivity, Server-Side Rendering improvements with Hydration, `inject()`-based DI improvements, and Angular CLI support for Vite/esbuild for faster builds, plus required inputs (`@Input({ required: true })`).

**Questions:**
40. What are Signals in Angular and how do they provide fine-grained reactivity compared to Zone.js-based change detection?
41. What is Hydration in SSR (Angular 16) and how does it avoid re-rendering the entire DOM on the client?
42. How does esbuild/Vite-based builder improve build and serve times compared to Webpack?
43. What is `@Input({ required: true })` and why is it useful for type safety?
44. What is `takeUntilDestroyed()` operator introduced for simplifying subscription cleanup?

---

### Angular 17 (2023)
- **Why it came up:** Major rebrand with new documentation, introduced new control flow syntax (`@if`, `@for`, `@switch`) replacing structural directives for better performance, Deferred Loading (`@defer`), and Signals became more stable.

**Questions:**
45. What is the new built-in control flow syntax (`@if`, `@for`, `@switch`) and how does it improve performance over `*ngIf`/`*ngFor`?
46. What is `@defer` block and how does it enable Deferred (lazy) loading of components at the template level?
47. How do Signals integrate with the new control flow and reactivity model in Angular 17?
48. What is the significance of `track` in the new `@for` syntax (replacing `trackBy`)?

---

### Angular 18 (2024)
- **Why it came up:** Signals became stable for inputs (`input()`), model inputs (`model()`), and queries (`viewChild()` signal-based), zoneless change detection moved to developer preview, and Material 3 support.

**Questions:**
49. What are Signal-based Inputs (`input()`) and Model Inputs (`model()`) and how do they differ from decorator-based `@Input()`?
50. What is Zoneless Change Detection (developer preview in Angular 18) and how does it work without Zone.js?
51. What are Signal Queries (`viewChild()`, `contentChild()`) and how do they differ from `@ViewChild()`?

---

### Angular 19 (2024/2025)
- **Why it came up:** Standalone became the default for new projects (NgModules optional), Signals and the new control flow became stable defaults, incremental hydration for SSR, and improved server routing.

**Questions:**
52. Why did Angular 19 make standalone components the default for new projects, deprecating NgModule-based scaffolding?
53. What is Incremental Hydration in SSR and how does it improve initial load performance?
54. How do linked Signals (`linkedSignal()`) work and what problem do they solve?

---

### Angular 20 (2025)
- **Why it came up:** Continued the zoneless roadmap (stable zoneless change detection support), template syntax improvements, and further reduction of boilerplate with Signals as the primary reactivity model.

**Questions:**
55. What does a fully Zoneless Angular application look like, and what are the benefits/trade-offs?
56. How do Signals replace `BehaviorSubject`-based patterns for local component state management?
57. How has the role of `NgModules` evolved — are they still relevant in modern Angular apps?

---

## Quick Reference: General Tips for Interview Prep
- Always relate answers to **real project examples** (e.g., "In my last project, I used `OnPush` + Signals to optimize a dashboard with 10k rows").
- For 4-year roles, expect **system design style** questions: "How would you structure a large enterprise Angular app?"
- Be ready to **write code on the spot**: custom pipes, custom directives, RxJS operator chains, reactive forms with `FormArray`.
- Brush up on **TypeScript fundamentals**: generics, utility types, decorators — these are frequently asked alongside Angular.
- Practice explaining **Change Detection** and **Signals vs Zone.js** — this is the most common advanced topic asked in 2025/2026 interviews.

---
*Good luck with your interview! 🚀*
