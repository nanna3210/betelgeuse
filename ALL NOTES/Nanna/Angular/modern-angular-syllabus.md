# Modern Angular Syllabus (2026 Edition)

A structured, ordered learning path to master modern Angular (Standalone APIs, Signals, new control flow, SSR/Hydration, Zoneless) from scratch to advanced/production level.

---

## Phase 0: Prerequisites (1 week)
1. **HTML5 & CSS3** — semantic tags, flexbox, grid, responsive design
2. **JavaScript (ES6+)** — let/const, arrow functions, destructuring, spread/rest, modules, promises, async/await, classes
3. **TypeScript Fundamentals**
   - Types, interfaces, enums, generics
   - Union/intersection types, utility types (`Partial`, `Pick`, `Omit`, `Record`)
   - Decorators (concept overview)
   - tsconfig basics
4. **Tooling**
   - Node.js & npm/yarn/pnpm
   - VS Code + Angular extensions
   - Git basics

---

## Phase 1: Angular Foundations (Week 1–2)

### 1.1 Getting Started
- What is Angular, framework vs library
- Angular CLI: `ng new`, `ng serve`, `ng build`, `ng generate`
- Project structure (modern standalone default — no `app.module.ts`)
- `main.ts`, `app.config.ts`, `bootstrapApplication()`

### 1.2 Components
- Component decorator, template, styles
- Standalone Components (default since Angular 19)
- Component selectors, inline vs external templates
- Interpolation `{{ }}`
- Property binding `[ ]`
- Event binding `( )`
- Two-way binding `[( )]` with `ngModel`

### 1.3 New Control Flow Syntax (Angular 17+)
- `@if / @else if / @else` (replaces `*ngIf`)
- `@for ... track` (replaces `*ngFor` + `trackBy`)
- `@switch / @case / @default` (replaces `*ngSwitch`)
- `@empty` block for `@for`

### 1.4 Directives
- Attribute directives (`ngClass`, `ngStyle`)
- Structural directives basics (legacy `*ngIf/*ngFor` for understanding existing codebases)
- Building a custom attribute directive

### 1.5 Component Communication
- `@Input()` decorator vs Signal-based `input()`
- `@Output()` + `EventEmitter` vs `output()`
- `model()` for two-way signal binding
- Content projection (`ng-content`, multi-slot with `select`)

---

## Phase 2: Reactivity with Signals (Week 3)

### 2.1 Signals Core (Stable since Angular 17/19)
- `signal()`, `computed()`, `effect()`
- Reading/writing signals (`.set()`, `.update()`)
- `linkedSignal()` for derived writable state
- Signal-based component inputs (`input()`, `input.required()`)
- Signal-based queries: `viewChild()`, `viewChildren()`, `contentChild()`, `contentChildren()`

### 2.2 Change Detection Evolution
- How Zone.js-based change detection worked (legacy understanding)
- `ChangeDetectionStrategy.OnPush`
- Zoneless change detection (stable in Angular 20) — `provideExperimentalZonelessChangeDetection()` → stable API
- Why Signals reduce reliance on Zone.js

### 2.3 Component Lifecycle
- Lifecycle hooks: `ngOnInit`, `ngOnChanges`, `ngAfterViewInit`, `ngOnDestroy`, etc.
- New `afterRender()` / `afterNextRender()` functions
- `DestroyRef` and `takeUntilDestroyed()`

---

## Phase 3: Dependency Injection & Services (Week 4)

### 3.1 Services
- Creating injectable services (`@Injectable({ providedIn: 'root' })`)
- Singleton vs scoped services

### 3.2 Modern DI
- `inject()` function (function-based DI, used outside constructors)
- Hierarchical injectors: Root, Environment, Element injector
- `InjectionToken` for configuration values
- Provider types: `useClass`, `useValue`, `useFactory`, `useExisting`
- `multi: true` providers (interceptors, validators)

---

## Phase 4: Templates, Directives & Pipes (Week 5)

### 4.1 Pipes
- Built-in pipes: `date`, `currency`, `uppercase`, `lowercase`, `json`, `async`
- Pure vs impure pipes
- Creating custom pipes
- Standalone pipes

### 4.2 Template References & ViewContainer
- `ng-template`, `TemplateRef`, `ViewContainerRef`
- `ng-container`
- Dynamic component creation (`ViewContainerRef.createComponent()`)
- `@defer` block (deferred/lazy loading at template level) — `@defer (on viewport)`, `(on interaction)`, `(on timer)`, `@placeholder`, `@loading`, `@error`

### 4.3 Directive Composition API
- Combining directives via `hostDirectives`

---

## Phase 5: Forms (Week 6)

### 5.1 Template-Driven Forms
- `FormsModule`, `ngModel`, basic validation

### 5.2 Reactive Forms (Primary focus for modern apps)
- `FormControl`, `FormGroup`, `FormArray`, `FormBuilder`
- Typed Reactive Forms (Angular 14+)
- Built-in validators & custom sync/async validators
- Cross-field validation
- Dynamic forms with `FormArray`
- `ControlValueAccessor` — building custom form controls
- Integrating Signals with forms (`toSignal()` for form value changes)

---

## Phase 6: HTTP, Observables & RxJS (Week 7)

### 6.1 HttpClient (Modern Provider-based)
- `provideHttpClient()` setup (standalone)
- GET, POST, PUT, DELETE requests
- Typed responses with generics

### 6.2 RxJS Essentials
- Observable vs Promise
- Subjects: `Subject`, `BehaviorSubject`, `ReplaySubject`, `AsyncSubject`
- Common operators: `map`, `filter`, `tap`, `debounceTime`, `distinctUntilChanged`
- Flattening operators: `switchMap`, `mergeMap`, `concatMap`, `exhaustMap`
- Combination operators: `combineLatest`, `forkJoin`, `withLatestFrom`
- Error handling: `catchError`, `retry`
- `shareReplay` for caching

### 6.3 Interop: RxJS ↔ Signals
- `toSignal()` and `toObservable()`
- When to use Signals vs Observables

### 6.4 HTTP Interceptors
- Functional interceptors (`HttpInterceptorFn`)
- Auth token injection, error handling, retry logic

---

## Phase 7: Routing (Week 8)

### 7.1 Basic Routing
- `provideRouter()` setup
- Route configuration, `RouterOutlet`, `routerLink`
- Route parameters (`ActivatedRoute`), query params

### 7.2 Advanced Routing
- Lazy loading with `loadComponent` / `loadChildren` (standalone)
- Functional Guards: `CanActivateFn`, `CanDeactivateFn`, `CanMatchFn`
- Resolvers (functional `ResolveFn`)
- Preloading strategies
- Nested/child routes, named outlets
- Route animations

---

## Phase 8: Styling & UI (Week 9)

### 8.1 Component Styling
- ViewEncapsulation (Emulated, None, ShadowDom)
- `:host`, `::ng-deep` (and alternatives)
- CSS custom properties for theming

### 8.2 Angular Animations
- `@angular/animations` basics
- Route transition animations

### 8.3 Angular Material / Component Libraries
- Setting up Angular Material (Material 3 / M3 theming, Angular 17+)
- Angular CDK: Overlay, Drag & Drop, Virtual Scroll, Layout

---

## Phase 9: State Management (Week 10)

### 9.1 Local State
- Signals-based state in services (`signal()` + `computed()`)
- Service-with-Signals pattern as a lightweight store

### 9.2 Global State Management
- NgRx Store fundamentals: Actions, Reducers, Selectors, Effects
- `@ngrx/signals` (SignalStore) — modern recommended approach
- `@ngrx/component-store` for local/feature state
- Comparing approaches: when to use plain Signals vs NgRx

---

## Phase 10: Testing (Week 11)

### 10.1 Unit Testing
- Jasmine + Karma / Jest setup
- `TestBed`, component/service/pipe testing
- Mocking dependencies with `spyOn`
- Testing Signals and computed values
- `fakeAsync`, `tick()`, `waitForAsync` for async testing

### 10.2 E2E Testing
- Cypress / Playwright basics for Angular apps

---

## Phase 11: Performance Optimization (Week 12)

- `OnPush` change detection + Signals
- `@defer` for lazy-loading heavy components
- `NgOptimizedImage` directive
- Virtual scrolling (CDK)
- Bundle analysis (`source-map-explorer`, esbuild stats)
- Tree-shaking, lazy loading modules/routes
- `trackBy` / `track` in `@for`
- Zoneless apps for reduced overhead

---

## Phase 12: Server-Side Rendering & PWA (Week 13)

### 12.1 SSR with Angular Universal
- `provideServerRendering()`, `provideClientHydration()`
- Full vs Incremental Hydration (Angular 19+)
- Server routing config

### 12.2 PWA
- Angular Service Worker setup
- Caching strategies, offline support

---

## Phase 13: Security (Week 13)

- XSS prevention & `DomSanitizer`
- CSRF protection with `HttpClient`
- Content Security Policy (CSP)
- Authentication patterns (JWT, route guards, interceptors)

---

## Phase 14: Build, Deployment & Tooling (Week 14)

- esbuild/Vite-based application builder (default since Angular 17+)
- Environment configuration & build configurations
- Differential builds, production optimization
- Deployment: Firebase, Vercel, Netlify, Docker/Nginx
- `ng update` for version migrations
- Angular Schematics — using and creating custom schematics

---

## Phase 15: Architecture & Best Practices (Week 15)

- Folder structure for large-scale standalone apps (feature-based)
- Smart vs Presentational (Dumb) components
- Barrel files — pros/cons
- Monorepo setups (Nx workspace)
- Micro-frontend architecture (Module Federation)
- Code style & linting (ESLint, Prettier)
- i18n (internationalization)

---

## Phase 16: Capstone & Interview Prep (Week 16)

- Build a full CRUD app: Standalone components + Signals + Reactive Forms + Routing + HTTP + Interceptors + SSR
- Add NgRx SignalStore for global state
- Add unit + e2e tests
- Optimize with `@defer`, `OnPush`/Zoneless, `NgOptimizedImage`
- Deploy to production
- Review interview question bank (Top 40 + version history)

---

## Recommended Study Order Summary

```
Prerequisites (TS/JS)
   ↓
Components, Templates, New Control Flow (@if/@for/@switch)
   ↓
Signals (signal, computed, effect, input/model/viewChild)
   ↓
Dependency Injection (inject(), providers, InjectionToken)
   ↓
Pipes, Templates, @defer
   ↓
Forms (Reactive Forms + Typed Forms)
   ↓
HTTP + RxJS + Interceptors
   ↓
Routing (functional guards/resolvers, lazy loading)
   ↓
Styling, Animations, Material/CDK
   ↓
State Management (Signals → NgRx SignalStore)
   ↓
Testing (Unit + E2E)
   ↓
Performance Optimization
   ↓
SSR / Hydration / PWA
   ↓
Security
   ↓
Build & Deployment
   ↓
Architecture & Best Practices
   ↓
Capstone Project + Interview Prep
```

---

## Key Modern Angular Shifts to Internalize Early
- **Standalone is default** — NgModules are now optional/legacy
- **Signals are the primary reactivity model** — Observables remain for async streams (HTTP, websockets)
- **New `@if/@for/@switch` control flow** replaces `*ngIf/*ngFor/*ngSwitch`
- **Functional DI/Guards/Interceptors** (`inject()`, `CanActivateFn`, `HttpInterceptorFn`) replace class-based patterns
- **Zoneless change detection** is the direction of the framework — write Signal-driven, OnPush-friendly code from the start
- **`@defer`** is the modern lazy-loading mechanism at the template level

---
*Follow this order top to bottom — each phase builds on the previous one. Spend extra time on Phase 2 (Signals) and Phase 6 (RxJS), as they form the backbone of modern Angular reactivity.*
