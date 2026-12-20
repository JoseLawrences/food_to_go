# Food to Go — Flutter Food Ordering Application

## Project Description

Food to Go is a Flutter-based food-ordering application designed for a college canteen environment. It allows students to browse available food outlets, view food items, manage their shopping cart, save favorite foods, and place orders.

The application uses Firebase services for user authentication and cloud-based data management. Firestore stores user profiles, food outlet information, menu items, shopping cart records, and order tickets.

The application also uses SharedPreferences for local settings and favorite food storage. Users can select a profile picture from their device gallery, which is saved locally rather than uploaded to Firebase Storage.

The project follows an MVVM-style structure to separate the user interface, application state, and data models.

## Objectives

- Provide a simple food-ordering interface for students.
- Allow users to browse active food outlets and their menus.
- Implement shopping cart functionality and price calculations.
- Allow users to save and manage favorite food items.
- Provide a temporary cart for adjusting item quantities before committing them to the main cart.
- Generate and manage order tickets after checkout.
- Support order status updates and ticket archiving.
- Store application data using Firebase Firestore.
- Save local preferences and favorite items using SharedPreferences.
- Allow users to update their account information and choose a local profile picture.
- Organize the source code using the Model-View-ViewModel (MVVM) pattern.

## Features

### Home and Menu

- **Home Screen** — Provides access to the available food outlets and other application sections.
- **Food Outlet Listing** — Displays active outlets retrieved from Firestore.
- **Menu Screen** — Displays available food items belonging to the selected outlet.
- **Food Availability** — Uses the item's availability status to determine whether it can be added to the cart.
- **Best Seller Calculation** — Calculates food popularity using quantities recorded in the user's available order tickets.

### Shopping Cart

- **Main Shopping Cart** — Displays items currently saved in the user's Firestore cart.
- **Quantity Management** — Allows users to increase or decrease the quantity of cart items.
- **Cart Total** — Calculates the total price using item quantities and subtotals.
- **Item Removal** — Removes items from the main cart.
- **Unavailable Item Validation** — Prevents checkout when the cart is empty or contains unavailable food items.

### Temporary Cart

The application includes a temporary cart that allows users to adjust a food item's quantity before saving it to the main shopping cart.

- Selecting a food item opens its temporary cart.
- If the item already exists in the main cart, its current quantity is loaded.
- Users can increase or decrease the temporary quantity.
- Selecting **Add to Cart** commits the temporary quantity to the main cart.
- Discarding the temporary cart does not change the main cart.

### Favorites System

- Allows users to add or remove food items from their favorites.
- Displays saved items in a dedicated Favorites Screen.
- Provides direct access to favorite food items.
- Saves favorite food IDs locally using SharedPreferences.
- Restores the saved favorites when the application is reopened.

### Account Management

Users can manage their account information through the Account Screen.

The account section supports:

- Viewing the user's email address.
- Updating the username.
- Updating the contact number.
- Selecting a profile picture from the device gallery.
- Previewing the selected picture before saving.
- Saving account information through the ViewModel and UserService.

The username and contact number are saved in Firestore. The profile picture is saved as a local file path using SharedPreferences.

**Important:** Profile pictures are stored locally on the current device. They are not uploaded to Firebase Storage and do not automatically synchronize between devices.

### Order Ticket System

The application generates an order ticket when a user successfully checks out.

Each ticket contains:

- Unique ticket ID.
- User ID.
- Date and time of order creation.
- Ordered food items.
- Food item names and outlet information.
- Individual food prices.
- Ordered quantities.
- Total order amount.
- Selected payment method.
- Current order status.

The ticket is saved in the Firestore `orders` collection.

### Order Status Management

The application supports the following ticket statuses:

- Pending
- Preparing
- Ready
- Completed

Staff accounts can access the orders collection, while regular users retrieve only their own orders.

### Ticket Archiving

The application supports ticket management through:

- **Archive** — Moves a ticket out of the active ticket list without permanently deleting it.
- **Restore** — Returns an archived ticket to the active ticket list.
- **Permanent Delete** — Deletes the ticket document from Firestore.

### Payment Methods

The ViewModel currently defines two payment method options:

- Counter Payment
- Online Payment (Pending)

These are payment selections recorded with the order. The current implementation does not establish an actual online payment gateway or process a real payment.

## Technology Stack

| Component | Technology |
|---|---|
| Framework | Flutter |
| Programming Language | Dart |
| State Management | ChangeNotifier |
| UI Updates | AnimatedBuilder and notifyListeners() |
| Navigation | Flutter Navigator and MaterialPageRoute |
| Authentication | Firebase Authentication |
| Cloud Database | Cloud Firestore |
| Local Storage | SharedPreferences |
| JSON Processing | Dart `dart:convert` |
| Gallery Selection | image_picker |
| Local Image Handling | dart:io |
| Theme Management | AppThemeController |
| Version Control | Git |

## Project Structure

The following files are part of the current account, model, service, and ViewModel implementation:

```text
food_to_go/
│
├── lib/
│   │
│   ├── models/
│   │   ├── cart_item.dart
│   │   ├── food_item.dart
│   │   ├── order_ticket.dart
│   │   └── user_profile.dart
│   │
│   ├── services/
│   │   ├── app_theme_controller.dart
│   │   └── user_service.dart
│   │
│   ├── viewmodels/
│   │   └── food_to_go_viewmodel.dart
│   │
│   └── views/
│       ├── account_screen.dart
│       └── settings_screen.dart
│
├── pubspec.yaml
└── README.md
```

Other screen and widget files are not listed here because this section focuses on the files involved in the current implementation.

## MVVM Architecture

The application follows an MVVM-style architecture to separate the interface, application logic, and data structures.

### Model

The Model represents the information used by the application.

- `food_item.dart` — Represents a food item, including its ID, name, outlet, price, and availability.
- `cart_item.dart` — Represents a cart item and its quantity and subtotal.
- `order_ticket.dart` — Represents an order ticket, including its ticket ID, user ID, date, items, total, payment method, status, and archive state.
- `user_profile.dart` — Represents the user's account information, including their name, username, email, role, contact number, and profile picture path.

### View

The View displays the application's interface and handles user interactions.

- `account_screen.dart` — Displays account information and allows users to edit their username, contact number, and local profile picture.
- `settings_screen.dart` — Provides access to application settings.
- Other screens display the food outlets, menus, shopping cart, favorites, and order tickets.

### ViewModel

`food_to_go_viewmodel.dart` manages the application's state and business logic.

Its responsibilities include:

- Initializing the application for the current user.
- Loading the user's profile.
- Retrieving active food outlets and menu items.
- Filtering food items by outlet.
- Synchronizing cart information with Firestore.
- Managing the temporary cart.
- Calculating cart quantities and prices.
- Managing favorite food items.
- Calculating the best-selling food items using order quantities.
- Retrieving order tickets.
- Generating new order tickets.
- Managing payment method selections.
- Updating ticket statuses.
- Archiving, restoring, and permanently deleting tickets.
- Updating account information through UserService.
- Managing application theme settings.
- Notifying the UI when application state changes.

## User Profile and Account Storage

The application uses two storage methods for account information.

| Information | Storage |
|---|---|
| Username | Firebase Firestore |
| Full Name | Firebase Firestore |
| Email | Firebase Firestore |
| Role | Firebase Firestore |
| Contact Number | Firebase Firestore |
| Profile Picture Path | SharedPreferences |

### Account Update Process

1. The Account Screen retrieves the current profile from the ViewModel.
2. The user edits their username or contact number.
3. The user can select a profile picture using `image_picker`.
4. The selected image is temporarily displayed in the Account Screen.
5. When Save Changes is selected, the Account Screen calls `updateAccount()` in the ViewModel.
6. The ViewModel calls the `updateProfile()` method in UserService.
7. UserService saves the username and contact number to Firestore.
8. If a new picture was selected, its local file path is saved using SharedPreferences.
9. The updated profile is retrieved and returned to the ViewModel.
10. The ViewModel updates the profile and calls `notifyListeners()`.
11. The Account Screen refreshes to display the updated information.

### Local Profile Picture Storage

Profile pictures are selected from the device gallery and stored using their local file paths.

The application uses a user-specific SharedPreferences key:

```dart
profile_picture_path_$uid
```

This prevents different user accounts on the same device from using the same saved profile-picture preference.

The application does not upload profile pictures to Firebase Storage.

## Data Storage and Synchronization

The application uses Firestore and SharedPreferences for different purposes.

| Data | Storage Location |
|---|---|
| User profiles | Firestore `users` collection |
| Food outlets | Firestore `outlets` collection |
| Menu items | Firestore menu subcollections |
| Shopping cart | Firestore `users/{uid}/cart` |
| Order tickets | Firestore `orders` collection |
| Favorite food IDs | SharedPreferences |
| Dark mode preference | SharedPreferences |
| Local profile picture path | SharedPreferences |

### Firestore Synchronization

The ViewModel uses Firestore snapshot listeners to retrieve updates.

- The outlet listener retrieves outlet information.
- The menu listener retrieves menu items through a collection-group query.
- The cart listener retrieves the current user's cart items.
- The order listener retrieves orders based on the user's role.

When Firestore data changes, the ViewModel updates its local application state and notifies the interface.

### Local Storage

SharedPreferences is used for information that does not require cloud synchronization.

Favorite food IDs are stored as JSON-encoded data using `dart:convert`.

The dark mode setting is stored as a Boolean value.

The profile picture preference stores a local image file path.

## Shopping Cart and Checkout Process

The application separates the temporary cart from the main cart.

### Temporary Cart Process

1. The user selects a food item.
2. The ViewModel checks whether the item already exists in the main cart.
3. The existing quantity is loaded, or the quantity starts at one.
4. The user adjusts the quantity.
5. The user selects Add to Cart.
6. The ViewModel commits the selected quantity to the main cart.
7. The updated quantity is saved to Firestore.

### Checkout Process

1. The user reviews the main cart.
2. The ViewModel checks whether the cart is empty.
3. The ViewModel checks whether any cart item is unavailable.
4. The selected payment method is validated.
5. A unique ticket ID is generated.
6. The order ticket is created with the cart items and total amount.
7. Firestore saves the ticket and deletes the corresponding cart records through a batch operation.
8. After the batch succeeds, the local cart state is cleared.
9. The application can display the order confirmation and ticket information.

## Order Ticket Management

The application uses the following ticket statuses:

| Status | Description |
|---|---|
| Pending | The order has been placed. |
| Preparing | The order is being prepared. |
| Ready | The order is ready for pickup. |
| Completed | The order has been completed. |

The ViewModel also supports the following ticket actions:

| Action | Result |
|---|---|
| Update Status | Changes the ticket's current status. |
| Archive | Sets `isArchived` to true. |
| Restore | Sets `isArchived` to false. |
| Permanent Delete | Removes the ticket document from Firestore. |

The active ticket list excludes archived tickets, while the archived ticket list displays tickets marked as archived.

## Navigation Flow

The application uses Flutter's Navigator for moving between screens.

The general food-ordering process is:

```text
Home Screen
     |
     v
Food Outlet Selection
     |
     v
Menu Screen
     |
     v
Food Item Selection
     |
     v
Temporary Cart
     |
     v
Add to Cart
     |
     v
Main Shopping Cart
     |
     v
Checkout and Payment Selection
     |
     v
Order Confirmation
     |
     v
Order Tickets
```

Other application sections include:

```text
Home Screen
   |
   +---- Favorites
   |
   +---- My Account
   |        |
   |        +---- Edit Profile
   |        |
   |        +---- Settings
   |
   +---- Order Tickets
            |
            +---- Active Tickets
            |
            +---- Archived Tickets
```

The same ViewModel instance is passed between screens to maintain consistent application state.

## Installation and Setup

### 1. Open the Project

Open the project folder in Visual Studio Code or another Flutter-compatible IDE.

```cmd
cd /d C:\shawn\Food-to-go\food_to_go
code .
```

### 2. Install Dependencies

Retrieve the packages listed in `pubspec.yaml`.

```cmd
flutter pub get
```

The project uses Firebase, SharedPreferences, and image_picker packages.

Firebase Storage is not required for the local profile-picture implementation.

### 3. Check for Code Issues

Run Flutter's analyzer:

```cmd
flutter analyze
```

Review any reported errors or warnings before running the application.

### 4. Run the Application

Start an Android emulator or connect a compatible Android device.

```cmd
flutter run
```

## Functional Testing

### Account Management

- Open the Account Screen.
- Verify that the username and contact number are displayed.
- Select a picture from the device gallery.
- Verify that the selected picture appears in the profile preview.
- Change the username and contact number.
- Save the changes.
- Reopen the Account Screen and verify that the information remains updated.
- Restart the application and verify that the locally saved profile picture is still available.

### Menu and Outlets

- Verify that active outlets are displayed.
- Select an outlet and open its menu.
- Verify that the correct food items and prices appear.
- Verify that unavailable items cannot be added to the cart.

### Shopping Cart

- Add a food item to the temporary cart.
- Increase and decrease its quantity.
- Commit the temporary cart to the main cart.
- Select an item already in the main cart and verify that its current quantity is loaded.
- Verify that the main cart displays the correct quantities and total price.
- Remove an item from the main cart.

### Favorites

- Mark a food item as a favorite.
- Open the Favorites Screen.
- Verify that the selected item appears.
- Remove an item from favorites.
- Restart the application and verify that saved favorites remain available.

### Order Tickets

- Add food items to the main cart.
- Select a payment method.
- Place an order.
- Verify that a unique ticket ID is generated.
- Verify that the ticket contains the correct items, quantities, and total.
- Update the ticket status.
- Archive a ticket.
- Restore an archived ticket.
- Permanently delete a ticket.

### Theme Settings

- Open the Settings Screen.
- Toggle dark mode.
- Verify that the application theme changes.
- Restart the application and verify that the selected theme preference remains saved.

## Current Limitations

- Profile pictures are saved locally and do not synchronize between devices.
- Removing application data may remove local preferences and saved profile-picture paths.
- Profile pictures are not uploaded to Firebase Storage.
- Online Payment (Pending) is a payment selection and does not represent a completed online transaction.
- Actual payment gateway integration is not implemented.
- Best-seller calculations depend on the order records available through the current user's order query.
- Firestore access depends on the configured Firebase project and security rules.
- The application requires appropriate internet connectivity for Firestore-based data operations.

## Future Improvements

- Add actual online payment processing.
- Implement cloud-based profile picture storage if cross-device profile synchronization is required.
- Improve error handling for Firestore operations.
- Add additional account validation.
- Improve the interface and responsiveness across different screen sizes.
- Add more detailed order notifications.
- Improve staff order management.
- Add additional reporting and analytics features.

## Project Status

**Enhanced Flutter Food Ordering Application**

Food to Go has developed beyond a basic local food-ordering prototype. The current implementation includes Firebase-backed user profiles, outlet and menu retrieval, cart synchronization, order ticket management, and account updates.

The application also supports local favorites, theme preferences, and profile picture selection through SharedPreferences.

The project demonstrates the use of Flutter, Firebase Firestore, ChangeNotifier, and an MVVM-style structure to organize a food-ordering application.
