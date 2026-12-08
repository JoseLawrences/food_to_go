
# Food to Go — Flutter Food Ordering Application

## 1. Project Overview

Food to Go is a Flutter-based food ordering application prototype designed for college students who want an easier way to order food from their campus canteen.

The main purpose of the application is to make food ordering more convenient, especially for students who have limited time between classes and want to spend less time waiting in line.

Through the application, students can browse different canteen outlets, view available food items, adjust their selected food quantities, manage their shopping cart, save favorite foods, and place sample orders.

The application also generates order tickets that users can review and manage through the My Tickets section.

Food to Go uses the Model-View-ViewModel (MVVM) approach to organize its application structure. It also uses SharedPreferences and JSON to store important application information locally.

## 2. Main Objectives

The main objectives of Food to Go are:

- To create a simple and user-friendly food ordering interface.
- To display different canteen outlets in an organized grid layout.
- To allow users to browse food items from their selected outlets.
- To provide a temporary cart where users can adjust quantities before confirming their selections.
- To provide a main shopping cart for reviewing committed food items.
- To calculate item subtotals and the overall order total automatically.
- To allow users to save their favorite food items.
- To generate order tickets after placing an order.
- To provide active and archived ticket management.
- To support soft deletion and permanent deletion of order tickets.
- To provide light and dark grayscale appearance settings.
- To save important information locally.
- To organize the application using the MVVM architecture.

## 3. Main Features

### 3.1 Dashboard / Home Screen

The Dashboard serves as the main page of the application.

It displays the available canteen outlets in a two-column grid layout instead of the previous vertical list.

Each outlet has a View Menu button that allows users to browse its available food items.

The dashboard also provides access to the shopping cart and logout function.

The bottom navigation bar contains four main sections:

- Home
- Favorites
- My Tickets
- Settings

Main purpose: To provide users with a central location for accessing the application's main features.

### 3.2 Available Outlets

The application currently contains three sample canteen outlets:

- WaffleTime
- Burp’nGo
- Coffee Shop

These outlets are displayed using a grid layout.

Users can select an outlet to view its available food items.

Main purpose: To organize the available canteen outlets and make browsing easier.

### 3.3 Menu Screen

After selecting an outlet, users are directed to its corresponding Menu Screen.

Each food item displays:

- Food name
- Description
- Price
- Favorite button
- Add button

The menu only displays food items belonging to the selected outlet.

When a user presses Add, the application opens the Temporary Cart instead of immediately adding the item to the main shopping cart.

Main purpose: To allow users to browse food items and prepare their selections before committing them to the main cart.

### 3.4 Temporary Cart

The Temporary Cart is a new feature that allows users to adjust the quantity of a selected food item before adding it to their main shopping cart.

It appears as a modal bottom sheet when the user presses the Add button from the Menu Screen.

Users can:

- View the selected food item.
- View its outlet and individual price.
- Increase the quantity.
- Decrease the quantity.
- View the calculated subtotal.
- Press Add to Cart to confirm the selection.

The Temporary Cart also checks whether the selected food item already exists in the main cart.

If the item already exists, the temporary cart starts with its previously saved quantity.

When the user confirms the selection, the main cart is updated with the new quantity instead of creating another entry for the same food item.

Main purpose: To let users adjust their food selections before committing them to the main shopping cart.

### 3.5 Main Shopping Cart

The Main Shopping Cart displays all food items that have been successfully committed through the Temporary Cart.

Unlike the previous version, the main cart no longer contains plus and minus quantity adjustment buttons.

Each item displays:

- Food name
- Canteen outlet
- Individual price
- Selected quantity
- Item subtotal
- Remove button

The remove button is represented by an X icon located at the upper-right portion of the item card.

The overall order total is automatically calculated based on the committed items.

Users can press Place Order to generate an order ticket.

Main purpose: To provide a final review of the selected food items before placing an order.

### 3.6 Favorites

The Favorites feature allows users to save food items that they frequently order or want to purchase later.

Instead of searching through the canteen outlets again, users can access their saved food items directly through the Favorites section.

Users can:

- View saved food items.
- View additional food details.
- Remove food items from favorites.
- Add favorite foods directly to the shopping cart.

The Favorites feature is accessible through the bottom navigation bar.

Main purpose: To make frequently ordered food easier to access.

### 3.7 Order Confirmation

After placing an order, the application generates a unique ticket ID.

The Order Confirmation Screen displays:

- Order confirmation message.
- Generated ticket number.
- Ordered food items.
- Item quantities.
- Item subtotals.
- Overall order total.
- Initial order status.

The confirmation screen automatically returns to the Home Screen after seven seconds.

Users can also press the OK button to return immediately.

Main purpose: To confirm that the order has been successfully recorded.

### 3.8 My Tickets

The My Tickets section allows users to view and manage their generated order tickets.

It contains two tabs:

**A. Active Tickets**

Displays tickets that have not been soft-deleted.

Users can:

- View ticket information.
- View ordered items.
- Check the total amount.
- Check the current order status.
- Update the order status.
- Delete tickets through soft deletion.

**B. Archived Tickets**

Displays tickets that have been soft-deleted.

Users can:

- View archived ticket information.
- Restore tickets to the Active section.
- Permanently delete unwanted tickets.

Main purpose: To provide an organized way of reviewing and managing previous orders.

### 3.9 Order Status Management

Each generated ticket has an order status.

The status follows this sequence:

Pending → Preparing → Ready → Completed

Users can press the Next Status button to move the ticket to its next stage.

The status changes are simulated within the application and are not connected to an actual canteen staff system.

Main purpose: To demonstrate a basic order status tracking feature.

### 3.10 Soft Delete and Permanent Delete

The application supports two types of ticket deletion.

**A. Soft Delete**

When users press Delete on an active ticket, the ticket is not permanently removed.

Instead, the application marks the ticket as archived.

The ticket disappears from the Active section and becomes available in the Archived section.

**B. Restore**

Users can restore an archived ticket.

The ticket returns to the Active section with its original order information.

**C. Permanent Delete**

Users can permanently remove an archived ticket.

Before permanent deletion, the application displays a confirmation dialog.

Once confirmed, the ticket is completely removed from the application's saved ticket records.

Main purpose: To allow users to organize their tickets without immediately losing their order history.

### 3.11 Settings and Appearance

The Settings section is accessible through the bottom navigation bar.

It currently contains an Appearance setting.

**Dark Mode**

Users can switch between:

- Light Mode
- Dark Mode

Dark Mode uses a dark grayscale color scheme throughout the application.

The appearance setting is saved locally using SharedPreferences.

When the application is reopened, it loads the previously selected appearance.

Main purpose: To provide users with control over the application's appearance.

## 4. Sample Canteen Outlets

The prototype currently contains three sample canteen outlets.

| Canteen Outlet | Sample Food Items |
|---|---|
| WaffleTime | Classic Waffle, Chocolate Waffle, Cheese Waffle |
| Burp’nGo | Classic Burger, Cheese Burger, French Fries |
| Coffee Shop | Iced Coffee, Hot Coffee, Chocolate Drink |

These sample products are currently stored directly in the application's source code.

## 5. Technology Used

| Technology | Purpose |
|---|---|
| Flutter | Used to develop the application's user interface. |
| Dart | Main programming language. |
| Firebase Core | Initializes Firebase services. |
| Firebase Authentication | Handles user authentication. |
| ChangeNotifier | Handles application state changes. |
| AnimatedBuilder | Updates the interface when ViewModel data changes. |
| Navigator | Handles screen navigation. |
| MaterialPageRoute | Opens application screens. |
| SharedPreferences | Stores application information locally. |
| JSON | Converts saved information into a format suitable for local storage. |
| Git | Tracks project changes and version history. |

## 6. Application Architecture

Food to Go follows the Model-View-ViewModel (MVVM) architecture.

The architecture separates the application's data, interface, and application logic.

### 6.1 Model

The Model contains the application's data structures.

The project includes:

- food_item.dart — Stores food item information, including its ID, name, outlet, description, and price.
- cart_item.dart — Stores selected food items and their quantities. It also calculates item subtotals.
- order_ticket.dart — Stores generated ticket information, ordered items, total amount, status, and archive state.

### 6.2 View

The View contains the screens and reusable UI components.

The project includes:

- home_screen.dart — Displays the dashboard, outlet grid, and bottom navigation.
- menu_screen.dart — Displays food items from the selected outlet.
- sub_cart_screen.dart — Provides temporary quantity adjustment before committing an item to the main cart.
- cart_screen.dart — Displays committed food items, quantities, subtotals, and the overall total.
- confirmation_screen.dart — Displays the generated order ticket for seven seconds.
- favorites_screen.dart — Displays saved favorite food items.
- food_detail_screen.dart — Displays additional information about a selected food item.
- tickets_screen.dart — Displays active and archived order tickets.
- settings_screen.dart — Provides the application's appearance settings.
- low_fi_card.dart — Contains reusable UI components.

### 6.3 ViewModel

The ViewModel connects the application's Models and Views.

The food_to_go_viewmodel.dart file handles:

- Providing the available canteen outlets.
- Providing the available food items.
- Filtering foods according to their outlets.
- Managing the temporary cart.
- Adjusting temporary cart quantities.
- Committing temporary cart selections to the main cart.
- Adding and removing main cart items.
- Calculating item subtotals and the overall total.
- Managing favorite food items.
- Generating order tickets.
- Updating order statuses.
- Soft-deleting tickets.
- Restoring archived tickets.
- Permanently deleting tickets.
- Saving and loading local application data.
- Managing the selected appearance setting.

## 7. Local Data Storage

Food to Go uses SharedPreferences and JSON to store important information locally.

The application currently uses the following storage keys:

| Storage Key | Information Saved |
|---|---|
| favorites | IDs of saved favorite food items. |
| cart | Food item IDs and their committed quantities. |
| tickets | Generated order ticket information, including items, totals, statuses, and archive state. |
| darkMode | Selected light or dark appearance setting. |

The Temporary Cart is not permanently saved.

It is only used to prepare a food selection before the user commits it to the main cart.

When the application starts, the ViewModel loads the saved information and updates the interface.

## 8. Application Navigation

The updated application navigation follows this structure:

```text
                    HOME
                     |
          +----------+----------+
          |          |          |
          v          v          v
        MENU      FAVORITES   MY TICKETS
          |                     |
          v                     v
     TEMPORARY CART           ACTIVE
          |                   ARCHIVED
          |
          v
       MAIN CART
          |
          v
 ORDER CONFIRMATION
          |
          v
         HOME

       SETTINGS
          |
          v
   APPEARANCE SETTING
     LIGHT / DARK
```

The application uses Flutter's Navigator system for screen navigation.

The dashboard also uses a BottomNavigationBar to switch between Home, Favorites, My Tickets, and Settings.

## 9. Functional Testing

The following tests can be performed to verify the application's updated functionality.

### Dashboard and Navigation

- Check if all three canteen outlets are displayed in a two-column grid.
- Select an outlet and verify that its menu appears.
- Check if Favorites can be accessed through the bottom navigation.
- Check if My Tickets can be accessed through the bottom navigation.
- Check if Settings can be accessed through the bottom navigation.
- Check if the shopping cart is accessible from the dashboard.

### Temporary Cart

- Select a food item from the menu.
- Press Add and verify that the Temporary Cart appears.
- Increase the selected quantity.
- Decrease the selected quantity.
- Check if the subtotal changes correctly.
- Press Add to Cart.
- Verify that the selected item appears in the Main Cart.
- Select the same food item again and verify that the temporary cart starts with the previously committed quantity.
- Change the quantity and confirm that the existing cart item is updated.

### Main Shopping Cart

- Verify that committed food items are displayed.
- Check if the individual item prices are correct.
- Check if the quantities are correct.
- Verify that the item subtotals are calculated correctly.
- Verify that the overall order total is correct.
- Remove an item using the X button.
- Verify that the overall total updates correctly.
- Confirm that plus and minus buttons are no longer displayed.

### Favorites

- Mark a food item as a favorite.
- Open Favorites through the bottom navigation.
- Check if the selected food item appears.
- Open the food details.
- Add a favorite item to the cart.
- Remove an item from Favorites.
- Restart the application and verify that favorites remain saved.

### Order Confirmation

- Add food items to the main cart.
- Place an order.
- Check if a ticket ID is generated.
- Verify that the ordered items and total amount are correct.
- Check if the confirmation screen returns to Home after seven seconds.
- Press OK and verify that it returns to Home immediately.

### My Tickets

- Generate an order ticket.
- Verify that it appears in Active Tickets.
- Update the order status.
- Press Delete on an active ticket.
- Verify that the ticket moves to Archived.
- Restore the archived ticket.
- Verify that it returns to Active.
- Permanently delete an archived ticket.
- Verify that the ticket is completely removed.

### Settings and Appearance

- Open Settings.
- Enable Dark Mode.
- Verify that the background, cards, app bars, and text change to the dark grayscale appearance.
- Navigate through the application and check that the dark theme remains active.
- Restart the application.
- Verify that the selected appearance is retained.
- Disable Dark Mode and verify that the light appearance returns.

### Local Data Storage

- Save favorite food items.
- Add food items to the main cart.
- Generate order tickets.
- Archive a ticket.
- Change the appearance setting.
- Restart the application.
- Verify that the saved information remains available.

## 10. Current Limitations

Although the application supports several working features, it still has some limitations:

- The food menu currently uses sample data instead of retrieving products from an actual canteen database.
- Food images are currently represented by placeholders.
- Application data is primarily stored locally.
- Saved information is limited to the device or browser where the application is running.
- Clearing application data or browser storage may remove locally saved information.
- There is no actual online payment system.
- Order status changes are simulated manually.
- There is no separate canteen staff interface.
- There is no real-time synchronization between different devices.
- The Temporary Cart is not saved if the application is closed before committing the selection.
- The application is still a prototype and is not intended for actual commercial food ordering.

## 11. Possible Future Improvements

The application can still be improved by adding:

- Actual food images and a more polished interface.
- A centralized database for storing food items and orders.
- Real-time order status updates.
- Notifications when orders are ready for pickup.
- Actual payment methods.
- Automatic food availability updates.
- Better order tracking and pickup identification.
- Cloud synchronization between devices.
- Additional appearance customization options.

## 12. Project Status

**Status: Enhanced Flutter Food Ordering Prototype**

Food to Go has progressed from a basic low-fidelity food ordering interface into a functional food ordering prototype.

The application currently demonstrates:

- Outlet browsing through a grid layout.
- Food menu browsing.
- Temporary cart quantity adjustment.
- Main shopping cart management.
- Automatic subtotal and total calculations.
- Favorite food management.
- Order ticket generation.
- Order status management.
- Soft deletion and permanent deletion.
- Ticket restoration.
- Light and dark grayscale appearance settings.
- Local data persistence.

The application also demonstrates the use of the Model-View-ViewModel architecture to separate the user interface, data models, and application logic.

Although some features remain simulated and the application does not yet use a centralized food ordering database, it provides a working foundation for further development.

The overall purpose of Food to Go is to demonstrate how a simple mobile application can make campus food ordering more organized, accessible, and convenient for students.
