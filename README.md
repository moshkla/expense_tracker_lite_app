# Expense Tracker Lite App

A feature-rich Flutter expense tracking application with modern UI, offline support, dynamic categories, receipt attachments, currency conversion, and data export capabilities.

## Features

### Core Functionality
- ✅ **Add, Edit, Delete Expenses** - Full CRUD operations for expense management
- ✅ **Dynamic Categories** - 7 default categories (Groceries, Gas, Entertainment, Shopping, News Paper, Transport, Rent) with ability to add custom categories
- ✅ **Custom Category Creation** - Add unlimited custom categories with 30+ icons and 10 color options
- ✅ **Receipt Attachments** - Attach photos of receipts using camera or gallery
- ✅ **Receipt Viewer** - View receipts with pinch-to-zoom in full-screen mode
- ✅ **Expense Details Screen** - Tap any expense to view full details including receipt
- ✅ **Local Storage** - Persistent storage using Hive (without adapters, storing as Maps)
- ✅ **Infinite Scrolling** - Paginated expense list with lazy loading (20 items per page)
- ✅ **Period Filtering** - Filter expenses by Today, This week, This month, This year, or All time

### Currency Conversion
- ✅ **EUR to USD Conversion** - Automatic currency conversion using exchangerate-api.com (free tier, no API key required)
- ✅ **Offline Support** - Expenses added offline are stored without conversion
- ✅ **Auto-Convert on Reconnect** - Pending conversions are processed automatically when internet is restored
- ✅ **Connectivity Monitoring** - Real-time network status tracking

### Export Features
- ✅ **CSV Export** - Export all expenses to CSV format
- ✅ **PDF Export** - Generate professional PDF reports with summaries
- ✅ **Popup Menu Access** - Easy access to export via 3-dot menu in header
- ✅ **File Management** - Automatic file saving with timestamps
- ✅ **Open Exported Files** - Quick access to exported files

### Modern UI/UX
- ✅ **Blue Gradient Design** - Modern blue gradient theme (#4C6EF5 to #5B7AFF)
- ✅ **Glassmorphic Balance Card** - Beautiful frosted glass effect on balance display
- ✅ **Category Grid Layout** - Intuitive category selection with icons
- ✅ **Material Design 3** - Following latest Material Design guidelines
- ✅ **Smooth Transitions** - Page transitions and UI animations throughout
- ✅ **Empty State** - User-friendly empty state when no expenses exist
- ✅ **Status Indicators** - Visual indicators for pending conversions and attached receipts

## Architecture

### State Management
- **BLoC Pattern** - Using flutter_bloc for state management
- **Events**: LoadExpenses, LoadMoreExpenses, AddExpense, UpdateExpense, DeleteExpense, ConvertPendingExpenses, ExportExpenses
- **States**: ExpenseInitial, ExpenseLoading, ExpenseLoaded, ExpenseLoadingMore, ExpenseError, ExpenseOperationSuccess, ExpenseExporting, ExpenseExported

### Project Structure
```
lib/
├── main.dart                      # App entry point with CategoryService initialization
├── bloc/
│   ├── expense_bloc.dart          # BLoC implementation
│   ├── expense_event.dart         # BLoC events
│   └── expense_state.dart         # BLoC states
├── models/
│   ├── expense.dart               # Expense model with receipt path
│   └── category.dart              # Dynamic category model
├── screens/
│   ├── home_screen.dart           # Main screen with balance card and expense list
│   ├── add_expense_screen.dart    # Add/Edit expense with category grid and receipt upload
│   └── expense_detail_screen.dart # Expense details with receipt viewer
└── services/
    ├── hive_service.dart          # Local storage (Hive)
    ├── category_service.dart      # Category CRUD operations
    ├── currency_service.dart      # Currency API integration
    ├── connectivity_service.dart  # Network monitoring
    └── export_service.dart        # CSV & PDF export

test/
├── bloc/
│   └── expense_bloc_test.dart     # BLoC unit tests
├── models/
│   ├── expense_test.dart          # Expense model tests
│   └── category_test.dart         # Category model tests
└── services/
    ├── category_service_test.dart # Category service tests
    ├── currency_service_test.dart # Currency service tests
    └── hive_service_test.dart     # Hive service tests
```

## Technical Details

### Data Storage
- **Hive** is used for local storage without type adapters
- Expenses are stored as `Map<String, dynamic>` in 'expenses' box
- Categories are stored as `Map<String, dynamic>` in 'categories' box
- Receipt images are stored in app documents directory (`/receipts/`)
- Automatic conversion from Map to Expense/Category models and vice versa
- Default categories are auto-loaded on first app launch

### Dynamic Category System
- **7 Default Categories**: Groceries, Gas, Entertainment, Shopping, News Paper, Transport, Rent
- **Custom Categories**: Users can create unlimited categories
- **Icon Selection**: 30+ Material Design icons available
- **Color Customization**: 10 vibrant colors to choose from
- **Persistent Storage**: All categories saved in Hive 'categories' box
- **CategoryService**: Provides CRUD operations for category management

### Receipt Management
- **Camera Integration**: Take photos directly from the app
- **Gallery Access**: Choose existing images from device
- **Automatic Storage**: Images saved to app documents directory
- **File Path Storage**: Receipt paths stored with expenses in Hive
- **Full-Screen Viewer**: View receipts with pinch-to-zoom functionality
- **Error Handling**: Graceful handling of missing or corrupted images

### API Integration
- **Exchange Rate API**: https://api.exchangerate-api.com/v4/latest/EUR
- No API key required (free tier)
- 10-second timeout for requests
- Graceful error handling

### Offline Handling
1. When offline, expenses are saved with `needsConversion: true`
2. Connectivity service monitors network status
3. When internet is restored, `ConvertPendingExpenses` event is triggered automatically
4. All pending expenses are converted and updated in storage

### Pagination
- Initial load: 20 expenses
- Infinite scroll triggers when user reaches 90% of list
- Loading indicator shown while fetching more items
- Smooth pagination without flicker
- Filter applies to all pagination results

### Period Filtering
- **Today**: Shows expenses from current day
- **This week**: Current week's expenses
- **This month**: Current month's expenses
- **This year**: Current year's expenses
- **All time**: No date filtering
- Real-time filter updates affecting balance and list
- Filter state persists during session

## Dependencies

```yaml
dependencies:
  flutter_bloc: ^8.1.6      # State management
  equatable: ^2.0.5         # Value equality
  hive: ^2.2.3              # Local database
  hive_flutter: ^1.1.0      # Hive Flutter integration
  path_provider: ^2.1.4     # File system access
  http: ^1.2.2              # HTTP requests
  connectivity_plus: ^6.0.5 # Network monitoring
  intl: ^0.19.0             # Internationalization
  uuid: ^4.5.1              # UUID generation
  pdf: ^3.11.1              # PDF generation
  csv: ^6.0.0               # CSV handling
  permission_handler: ^11.3.1 # Permissions
  path: ^1.9.0              # Path manipulation
  open_file: ^3.5.7         # Open files
  flutter_slidable: ^3.1.1  # Swipe actions
  image_picker: ^1.1.2      # Camera and gallery access

dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.7         # BLoC testing utilities
  mocktail: ^1.0.4          # Mocking library
  flutter_lints: ^6.0.0     # Linting rules
```

## Permissions

### Android (AndroidManifest.xml)
- `INTERNET` - For API calls
- `ACCESS_NETWORK_STATE` - For connectivity monitoring
- `CAMERA` - For taking receipt photos
- `WRITE_EXTERNAL_STORAGE` - For export (Android ≤ 32)
- `READ_EXTERNAL_STORAGE` - For export (Android ≤ 32)
- `READ_MEDIA_IMAGES` - For modern Android storage and gallery access
- `READ_MEDIA_VIDEO` - For media access
- `READ_MEDIA_AUDIO` - For media access

### iOS (Info.plist)
- `NSCameraUsageDescription` - Camera access for receipt photos
- `NSPhotoLibraryUsageDescription` - Photo library access for receipts
- `NSPhotoLibraryAddUsageDescription` - Permission to save photos

## Getting Started

### Prerequisites
- Flutter SDK (3.10.0 or higher)
- Dart SDK (3.10.0 or higher)
- Android Studio / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd expense_tracker_lite_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Build for Release

**Important:** Due to the dynamic category system that uses non-constant `IconData` instantiation, you must use the `--no-tree-shake-icons` flag when building for release.

**Android APK:**
```bash
flutter build apk --release --no-tree-shake-icons
```

**Android App Bundle:**
```bash
flutter build appbundle --release --no-tree-shake-icons
```

**iOS:**
```bash
flutter build ios --release --no-tree-shake-icons
```

## Usage

### Basic Operations
1. **Add Expense**: Tap the '+' button at the bottom
   - Enter amount in EUR
   - Select date
   - Choose category from grid (or create new one)
   - Optionally attach receipt photo
   - Tap 'Save'

2. **View Expense Details**: Tap on any expense card
   - See full expense information
   - View attached receipt (if any)
   - Pinch to zoom on receipt image

3. **Create Custom Category**: 
   - Tap 'Add Category' in category grid
   - Enter category name
   - Select icon (30+ options)
   - Choose color (10 options)
   - Tap 'Add'

4. **Attach Receipt**:
   - Tap 'Attach Receipt' in add expense screen
   - Choose 'Take Photo' or 'Choose from Gallery'
   - Photo is automatically saved
   - Tap X to remove receipt

5. **Filter Expenses**: Select period from dropdown
   - Today, This week, This month, This year, All time
   - Balance and list update automatically

6. **Export Data**: Tap the 3-dot menu in header
   - Select CSV or PDF format
   - File is saved to Downloads
   - Tap to open exported file

7. **Offline Mode**: 
   - Add expenses without internet
   - Expenses marked as 'Pending' conversion
   - Auto-converts when internet restored

## Features Breakdown

### 1. Expense Management
- Form validation for all fields
- Date picker for expense date
- Amount in EUR with decimal support
- Description auto-filled from category name
- Receipt attachment with camera/gallery

### 2. Dynamic Category System
- 7 pre-loaded default categories on first launch
- Create unlimited custom categories
- Choose from 30+ Material Design icons
- Select from 10 vibrant colors
- Categories persist in Hive storage
- Delete/edit custom categories (coming soon)

### 3. Receipt Management
- Take photo with camera
- Select from photo gallery
- Automatic file storage in app directory
- Receipt thumbnail in expense details
- Full-screen zoomable viewer (pinch-to-zoom)
- Remove receipt option
- Persistent storage across app restarts

### 4. Currency Conversion
- Automatic EUR to USD conversion
- Real-time exchange rates
- Offline queue for pending conversions
- Visual indicator for unconverted expenses
- Auto-retry on network restore

### 5. Period Filtering
- Filter by Today, This week, This month, This year, All time
- Real-time balance calculation based on filter
- Filter affects both list and total
- Smooth UI updates on filter change

### 6. Infinite Scrolling
- Loads 20 expenses at a time
- Smooth scroll performance
- Loading indicator at bottom
- No duplicate loading
- Works with active filters

### 7. Export Functionality
- **CSV**: Simple comma-separated format with all fields
- **PDF**: Professional report with:
  - Header with generation date
  - Paginated tables (15 per page)
  - Summary with totals
  - Page numbers
  - Category breakdown

### 8. Modern UI Design
- Blue gradient theme (#4C6EF5 to #5B7AFF)
- Glassmorphic balance card with blur effect
- White cards with subtle shadows
- Rounded corners and smooth transitions
- Category icons with color coding
- Empty state with friendly messaging
- Status indicators (pending, receipt attached)

## Known Limitations

1. **Single Currency Support**: Only EUR to USD conversion
2. **Storage Limits**: Hive has no practical limits but performance may degrade with 1000+ expenses
3. **Receipt Storage**: Images stored locally, not backed up to cloud
4. **Category Editing**: Cannot edit or delete default categories (custom categories only)
5. **Export Permissions**: May require manual permission grant on some Android versions
6. **API Rate Limiting**: Free tier has rate limits (should be sufficient for normal use)
7. **Receipt File Size**: Large images are compressed but not optimized for storage
8. **Build Requirement**: Must use `--no-tree-shake-icons` flag for release builds due to dynamic icon system

## CI/CD

The project includes GitHub Actions workflows for automated testing and building:

### Continuous Integration Workflow
Located at `.github/workflows/ci.yml`, the workflow:
- ✅ Triggers on push to `main` or `develop` branches
- ✅ Triggers on pull requests to `main` or `develop` branches
- ✅ Runs on Ubuntu latest
- ✅ Sets up Java 17 and Flutter stable channel
- ✅ Installs dependencies
- ✅ Optionally verifies code formatting
- ✅ Optionally analyzes code for issues
- ✅ Optionally runs unit tests
- ✅ Builds release APK with `--no-tree-shake-icons` flag
- ✅ Uploads APK as artifact (30-day retention)

**Viewing CI/CD Results:**
- Go to the "Actions" tab in your GitHub repository
- Click on any workflow run to see details
- Download the built APK from the "Artifacts" section

**Manual Workflow Trigger:**
You can also manually trigger the workflow from the Actions tab.

## Testing

The app includes comprehensive unit tests for all core functionality:

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/bloc/expense_bloc_test.dart
```

**Test Coverage:**
- ✅ Expense BLoC (all events and states)
- ✅ Expense Model (serialization, equality)
- ✅ Category Model (serialization, defaults)
- ✅ Category Service (CRUD operations)
- ✅ Currency Service (API integration, error handling)
- ✅ Hive Service (storage operations)

## Future Enhancements

- [ ] Edit/delete custom categories
- [ ] Multiple currency support
- [ ] Expense statistics and charts
- [ ] Budget tracking and alerts
- [ ] Recurring expenses
- [ ] Cloud backup with Firebase
- [ ] Receipt OCR for automatic data extraction
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Advanced filtering (by category, amount range)
- [ ] Search functionality
- [ ] Expense tags and notes
- [ ] Split expenses between categories
- [ ] Export individual category reports

## License

This project is licensed under the MIT License.

## Screenshots

### Home Screen
- Blue gradient balance card showing total expenses
- Period filter dropdown (Today, This week, etc.)
- Expense list with category icons and colors
- 3-dot menu for CSV/PDF export

### Add Expense Screen
- Amount input field
- Date selector
- Receipt attachment with camera/gallery
- Category grid with custom icons/colors
- "Add Category" option

### Expense Detail Screen
- Large amount display
- Category, description, and date
- Receipt thumbnail (if attached)
- Full-screen receipt viewer

### Add Category Dialog
- Category name input
- Icon selector (30+ icons in grid)
- Color picker (10 colors)
- Real-time preview

## Author

Developed as a technical task demonstration for Inovola.

## Changelog

### Version 1.1.0 (Current)
- ✅ Complete expense CRUD operations
- ✅ Dynamic category system with custom categories
- ✅ Receipt attachment and viewer
- ✅ Period-based filtering
- ✅ Modern blue gradient UI
- ✅ EUR to USD currency conversion
- ✅ CSV and PDF export
- ✅ Offline support with auto-sync
- ✅ Comprehensive unit tests
- ✅ GitHub Actions CI/CD pipeline
- ✅ Automated builds and artifact uploads
- ✅ Fixed: Widget recycling issue in expense list (ValueKey implementation)
- ✅ Fixed: Hive indexing error in delete/update operations
- ✅ Fixed: Double navigation pop causing black screen
- ✅ Fixed: Data duplication on network reconnect

