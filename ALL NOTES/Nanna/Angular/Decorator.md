---
notion_page_id: 3f5db6aa-17a8-81cb-88f8-fb4f2f16028d
---
In Angular (and TypeScript), **decorators** are a special kind of declaration that can be attached to a class, method, property, or parameter to provide additional metadata. They are widely used in Angular to modify classes and their behavior, often for dependency injection, lifecycle hooks, and more. Here is an explanation of the four types of decorators:

### 1. **Class Decorators**

A **class decorator** is applied to a class definition. It is typically used to modify or annotate the class with additional metadata. In Angular, class decorators are commonly used to define components, services, directives, and modules.

#### Common Angular Class Decorators:
- `@Component`
- `@Directive`
- `@Injectable`
- `@NgModule`

#### Example: `@Component`

```typescript
import { Component } from '@angular/core';

@Component({
  selector: 'app-root',
  template: '<h1>Hello, World!</h1>',
  styleUrls: ['./app.component.css']
})
export class AppComponent {
  title = 'My Angular App';
}
```

In this example, the `@Component` decorator is applied to the `AppComponent` class. It tells Angular that this class is a component and provides metadata like the template, style, and selector.

### 2. **Property Decorators**

A **property decorator** is applied to a class property. It is used to inject services, define inputs or outputs, or provide metadata about a property.

#### Common Angular Property Decorators:
- `@Input()`: Marks a property as an input property, which allows data to be passed from a parent component.
- `@Output()`: Marks a property as an output property, allowing it to emit events to a parent component.
- `@HostBinding()`: Binds a property to a host element's attribute.
- `@ViewChild()`: Allows access to a child component or DOM element in the view.

#### Example: `@Input`

```typescript
import { Component, Input } from '@angular/core';

@Component({
  selector: 'child-component',
  template: '<p>{{ message }}</p>'
})
export class ChildComponent {
  @Input() message: string; // The parent component can pass the value to this property
}
```

In this example, the `@Input()` decorator marks the `message` property as an input property, allowing the parent component to bind to it.

### 3. **Method Decorators**

A **method decorator** is applied to methods inside a class. It is often used for tasks like binding event handlers or interacting with lifecycle hooks.

#### Common Angular Method Decorators:
- `@HostListener()`: Listens to events on the host element.
- `@Effect()`: In NgRx (a state management library), it's used to define effects (side effects of actions).

#### Example: `@HostListener`

```typescript
import { Directive, HostListener } from '@angular/core';

@Directive({
  selector: '[appHighlight]'
})
export class HighlightDirective {

  @HostListener('mouseenter') onMouseEnter() {
    console.log('Mouse entered');
  }

  @HostListener('mouseleave') onMouseLeave() {
    console.log('Mouse left');
  }
}
```

In this example, the `@HostListener()` decorator is applied to methods that listen for the `mouseenter` and `mouseleave` events on the host element where the directive is applied.

### 4. **Parameter Decorators**

A **parameter decorator** is applied to a constructor parameter. It's primarily used to configure dependency injection in Angular. The parameter decorator provides metadata that Angular's dependency injection system uses to inject the appropriate services.

#### Common Angular Parameter Decorator:
- `@Inject()`: Specifies a custom token to inject a dependency.

#### Example: `@Inject`

```typescript
import { Component, Inject } from '@angular/core';
import { APP_CONFIG, AppConfig } from './app.config';

@Component({
  selector: 'app-root',
  template: '<h1>{{ title }}</h1>'
})
export class AppComponent {
  title: string;

  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    this.title = config.title;
  }
}
```

In this example, the `@Inject()` decorator is used in the constructor to inject a dependency with a custom token (`APP_CONFIG`). This allows the `AppComponent` to access specific configuration data.

---

### Summary:

1. **Class Decorators**: Modify or annotate class declarations. Examples include `@Component`, `@Directive`, `@Injectable`, `@NgModule`.
   
2. **Property Decorators**: Applied to class properties. Examples include `@Input()`, `@Output()`, `@ViewChild()`, and `@HostBinding()`.

3. **Method Decorators**: Applied to methods within a class to bind methods to events or lifecycle hooks. Examples include `@HostListener()`.

4. **Parameter Decorators**: Applied to constructor parameters to define how dependencies are injected into the class. Examples include `@Inject()`.

Each type of decorator serves a unique purpose, enhancing the behavior and capabilities of Angular applications by adding metadata and instructions.